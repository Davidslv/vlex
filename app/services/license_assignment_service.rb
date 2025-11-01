class LicenseAssignmentService
  def self.available_licenses_for_product(account, product)
    total = total_licenses_for_product(account, product)
    used = used_licenses_for_product(account, product)
    [ total - used, 0 ].max
  end

  def self.total_licenses_for_product(account, product)
    Subscription.where(account: account, product: product)
                .active
                .sum(:number_of_licenses)
  end

  def self.used_licenses_for_product(account, product)
    LicenseAssignment.where(account: account, product: product).count
  end

  def self.bulk_assign(account:, product_ids:, user_ids:)
    errors = []
    assignments_to_create = []

    # Validate each combination
    product_ids.each do |product_id|
      product = Product.find(product_id)
      available = available_licenses_for_product(account, product)

      # Count how many new assignments we need for this product
      needed = 0
      user_ids.each do |user_id|
        user = User.find(user_id)
        # Check if assignment already exists and subscription is active
        existing_assignment = LicenseAssignment.where(
          account: account,
          user: user,
          product: product
        ).first

        active_subscription_exists = Subscription.where(
          account: account,
          product: product
        ).active.exists?

        if existing_assignment && active_subscription_exists
          errors << I18n.t("license_assignments.service_errors.user_already_has_license", user_name: user.name, product_name: product.name)
        else
          needed += 1
          assignments_to_create << {
            account: account,
            user: user,
            product: product
          }
        end
      end

      # Check if we have enough licenses
      if needed > available
        if available == 1
          errors << I18n.t("license_assignments.service_errors.insufficient_licenses_one", count: available, product_name: product.name)
        else
          errors << I18n.t("license_assignments.service_errors.insufficient_licenses_many", count: available, product_name: product.name)
        end
      end
    end

    # If there are errors, don't create any assignments
    if errors.any?
      return { success: false, errors: errors }
    end

    # Create all assignments in a transaction
    begin
      ActiveRecord::Base.transaction do
        assignments_to_create.each do |assignment_data|
          LicenseAssignment.create!(assignment_data)
        end
      end
      { success: true, errors: [] }
    rescue ActiveRecord::RecordInvalid => e
      { success: false, errors: [ e.message ] }
    end
  end

  def self.bulk_unassign(account:, product_ids:, user_ids:)
    return { success: false, errors: [ I18n.t("license_assignments.service_errors.no_products_specified") ] } if product_ids.empty?
    return { success: false, errors: [ I18n.t("license_assignments.service_errors.no_users_specified") ] } if user_ids.empty?

    # Convert to integers
    product_ids = product_ids.map(&:to_i).reject(&:zero?).uniq
    user_ids = user_ids.map(&:to_i).reject(&:zero?).uniq

    # Find all assignments that match the product/user combinations for this account
    assignments = LicenseAssignment.where(
      account: account,
      product_id: product_ids,
      user_id: user_ids
    )

    if assignments.empty?
      return { success: false, errors: [ I18n.t("license_assignments.service_errors.no_matching_assignments") ] }
    end

    count = assignments.count
    assignments.destroy_all
    { success: true, errors: [], count: count }
  end

  def self.products_with_license_info(account, only_with_active_subscriptions: true)
    products_with_licenses = Product.all.map do |product|
      total = total_licenses_for_product(account, product)
      used = used_licenses_for_product(account, product)
      available = available_licenses_for_product(account, product)

      {
        product: product,
        total: total,
        used: used,
        available: available
      }
    end

    if only_with_active_subscriptions
      products_with_licenses.select { |p| p[:total] > 0 }
    else
      products_with_licenses
    end
  end

  # Returns a hash mapping user_id => array of products for which the user has active licenses
  # This efficiently loads all data in batch to avoid N+1 queries
  def self.users_with_active_products(account)
    # Get all active subscriptions for this account with their products
    active_subscriptions = Subscription.where(account: account).active.includes(:product)
    active_product_ids = active_subscriptions.pluck(:product_id).uniq

    # Get all license assignments for users in this account with their products
    # Only for products that have active subscriptions
    assignments = LicenseAssignment
      .where(account: account, product_id: active_product_ids)
      .includes(:user, :product)

    # Build hash: user_id => [product, product, ...]
    users_products = {}
    assignments.each do |assignment|
      user_id = assignment.user_id
      users_products[user_id] ||= []
      users_products[user_id] << assignment.product
    end

    users_products
  end
end
