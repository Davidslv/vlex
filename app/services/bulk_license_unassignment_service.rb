# Service responsible for bulk unassignment of licenses
# Follows Single Responsibility Principle - only handles unassignment operations
class BulkLicenseUnassignmentService
  def initialize(account:, product_ids:, user_ids:)
    @account = account
    @product_ids = normalize_ids(product_ids)
    @user_ids = normalize_ids(user_ids)
  end

  def call
    return error_result(:no_products) if @product_ids.empty?
    return error_result(:no_users) if @user_ids.empty?

    assignments = find_matching_assignments
    return error_result(:no_matching_assignments) if assignments.empty?

    unassign(assignments)
  end

  private

  def normalize_ids(ids)
    ids.map(&:to_i).reject(&:zero?).uniq
  end

  def find_matching_assignments
    LicenseAssignment.where(
      account: @account,
      product_id: @product_ids,
      user_id: @user_ids
    )
  end

  def unassign(assignments)
    count = assignments.count
    assignments.destroy_all

    { success: true, errors: [], count: count }
  end

  def error_result(type)
    error_key = {
      no_products: "license_assignments.service_errors.no_products_specified",
      no_users: "license_assignments.service_errors.no_users_specified",
      no_matching_assignments: "license_assignments.service_errors.no_matching_assignments"
    }[type]

    { success: false, errors: [I18n.t(error_key)] }
  end
end

