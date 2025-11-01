class LicenseAssignmentService
  def self.available_licenses_for_product(account, product)
    total = total_licenses_for_product(account, product)
    used = used_licenses_for_product(account, product)
    [total - used, 0].max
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
          errors << "#{user.name} already has an active license for #{product.name}"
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
        errors << "#{product.name} has insufficient licenses. Available: #{available}, Needed: #{needed}"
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
      { success: false, errors: [e.message] }
    end
  end

  def self.bulk_unassign(account:, assignment_ids:)
    return { success: false, errors: ['No assignments specified'] } if assignment_ids.empty?

    # Filter out any invalid IDs and ensure they're integers
    assignment_ids = assignment_ids.map(&:to_i).reject(&:zero?).uniq

    assignments = LicenseAssignment.where(id: assignment_ids, account: account)

    if assignments.empty?
      return { success: false, errors: ['No valid assignments found'] }
    end

    if assignments.count != assignment_ids.count
      found_ids = assignments.pluck(:id)
      missing_ids = assignment_ids - found_ids
      return { success: false, errors: ["Some assignments could not be found: #{missing_ids.join(', ')}"] }
    end

    count = assignments.count
    assignments.destroy_all
    { success: true, errors: [], count: count }
  end
end

