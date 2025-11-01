class BulkLicenseAssignmentService
  def initialize(account:, product_ids:, user_ids:)
    @account = account
    @product_ids = normalize_ids(product_ids)
    @user_ids = normalize_ids(user_ids)
    @errors = []
    @created_count = 0
  end

  def call
    return validation_error if @product_ids.empty? || @user_ids.empty?

    products = Product.where(id: @product_ids)
    users = User.where(id: @user_ids, account: @account)

    return validation_error if products.empty? || users.empty?

    validate_and_create_assignments(products, users)

    if @errors.any?
      { success: false, errors: @errors }
    else
      { success: true, errors: [], count: @created_count }
    end
  end

  private

  def normalize_ids(ids)
    ids.map(&:to_i).reject(&:zero?).uniq
  end

  def validation_error
    errors = []
    errors << I18n.t("flash.select_product_and_user") if @product_ids.empty? || @user_ids.empty?
    { success: false, errors: errors }
  end

  def validate_and_create_assignments(products, users)
    subscription_totals = Subscription
      .where(account: @account, product: products)
      .active
      .group(:product_id)
      .sum(:number_of_licenses)

    assignment_counts = LicenseAssignment
      .where(account: @account, product: products)
      .group(:product_id)
      .count

    existing_assignments = LicenseAssignment
      .where(account: @account, product: products, user: users)
      .pluck(:product_id, :user_id)
      .to_set

    assignments_to_create = []

    products.each do |product|
      total = subscription_totals[product.id] || 0
      used = assignment_counts[product.id] || 0
      available = [total - used, 0].max
      requested_count = 0

      users.each do |user|
        next if existing_assignments.include?([product.id, user.id])

        requested_count += 1
      end

      if requested_count > available
        @errors << "Only #{available} license(s) available"
        next
      end

      users.each do |user|
        next if existing_assignments.include?([product.id, user.id])

        assignments_to_create << {
          account: @account,
          product: product,
          user: user
        }
      end
    end

    if @errors.empty? && assignments_to_create.any?
      LicenseAssignment.create!(assignments_to_create)
      @created_count = assignments_to_create.size
    end
  rescue ActiveRecord::RecordInvalid => e
    @errors << e.message
  end
end
