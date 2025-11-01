# Service responsible for bulk assignment of licenses
# Follows Single Responsibility Principle - only handles assignment operations
class BulkLicenseAssignmentService
  def initialize(account:, product_ids:, user_ids:)
    @account = account
    @product_ids = normalize_ids(product_ids)
    @user_ids = normalize_ids(user_ids)
    @errors = []
    @assignments_to_create = []
  end

  def call
    return validation_error if invalid_input?

    load_all_data
    validate_and_prepare_assignments
    return error_result if @errors.any?

    create_assignments
  end

  private

  def normalize_ids(ids)
    ids.map(&:to_i).reject(&:zero?).uniq
  end

  def invalid_input?
    @product_ids.empty? || @user_ids.empty?
  end

  def validation_error
    errors = []
    errors << I18n.t("license_assignments.service_errors.no_products_specified") if @product_ids.empty?
    errors << I18n.t("license_assignments.service_errors.no_users_specified") if @user_ids.empty?
    { success: false, errors: errors }
  end

  def load_all_data
    @products = load_products
    @users = load_users
    @existing_assignments = load_existing_assignments
    @active_subscriptions = load_active_subscriptions
    @license_counts = load_license_counts
  end

  def load_products
    Product.where(id: @product_ids).index_by(&:id)
  end

  def load_users
    User.where(id: @user_ids).index_by(&:id)
  end

  def load_existing_assignments
    LicenseAssignment
      .where(account: @account, product_id: @product_ids, user_id: @user_ids)
      .index_by { |a| [a.product_id, a.user_id] }
  end

  def load_active_subscriptions
    Subscription
      .where(account: @account, product_id: @product_ids)
      .active
      .index_by(&:product_id)
  end

  def load_license_counts
    {
      subscription_totals: Subscription
        .where(account: @account, product_id: @product_ids)
        .active
        .group(:product_id)
        .sum(:number_of_licenses),
      assignment_counts: LicenseAssignment
        .where(account: @account, product_id: @product_ids)
        .group(:product_id)
        .count
    }
  end

  def validate_and_prepare_assignments
    @product_ids.each do |product_id|
      validate_product(product_id)
    end
  end

  def validate_product(product_id)
    product = @products[product_id]
    return unless product

    available = calculate_available_licenses(product_id)
    needed = calculate_needed_assignments(product_id, available)

    validate_license_availability(product, needed, available)
  end

  def calculate_available_licenses(product_id)
    total = @license_counts[:subscription_totals][product_id] || 0
    used = @license_counts[:assignment_counts][product_id] || 0
    [total - used, 0].max
  end

  def calculate_needed_assignments(product_id, available)
    needed = 0

    @user_ids.each do |user_id|
      result = validate_and_prepare_assignment(product_id, user_id)
      if result[:can_create]
        needed += 1
        @assignments_to_create << result[:assignment_data]
      end
    end

    needed
  end

  def validate_and_prepare_assignment(product_id, user_id)
    product = @products[product_id]
    user = @users[user_id]

    unless product && user
      return { can_create: false }
    end

    existing_assignment = @existing_assignments[[product_id, user_id]]
    active_subscription = @active_subscriptions[product_id]

    if existing_assignment && active_subscription
      @errors << I18n.t("license_assignments.service_errors.user_already_has_license",
                        user_name: user.name, product_name: product.name)
      return { can_create: false }
    end

    { can_create: true, assignment_data: build_assignment_data(product_id, user_id) }
  end


  def build_assignment_data(product_id, user_id)
    {
      account: @account,
      user: @users[user_id],
      product: @products[product_id]
    }
  end

  def validate_license_availability(product, needed, available)
    return if needed <= available

    error_message = if available == 1
      I18n.t("license_assignments.service_errors.insufficient_licenses_one",
             count: available, product_name: product.name)
    else
      I18n.t("license_assignments.service_errors.insufficient_licenses_many",
             count: available, product_name: product.name)
    end

    @errors << error_message
  end

  def create_assignments
    ActiveRecord::Base.transaction do
      @assignments_to_create.each do |assignment_data|
        LicenseAssignment.create!(assignment_data)
      end
    end

    { success: true, errors: [] }
  rescue ActiveRecord::RecordInvalid => e
    { success: false, errors: [e.message] }
  end

  def error_result
    { success: false, errors: @errors }
  end
end

