# Facade/Adapter class for backward compatibility
# Delegates to focused service and query objects
# This allows gradual migration without breaking existing code
class LicenseAssignmentService
  # Delegate to query object
  def self.available_licenses_for_product(account, product)
    LicenseAvailabilityQuery.new(account: account, product: product).available_licenses
  end

  def self.total_licenses_for_product(account, product)
    LicenseAvailabilityQuery.new(account: account, product: product).total_licenses
  end

  def self.used_licenses_for_product(account, product)
    LicenseAvailabilityQuery.new(account: account, product: product).used_licenses
  end

  # Delegate to service objects
  def self.bulk_assign(account:, product_ids:, user_ids:)
    BulkLicenseAssignmentService.new(
      account: account,
      product_ids: product_ids,
      user_ids: user_ids
    ).call
  end

  def self.bulk_unassign(account:, product_ids:, user_ids:)
    BulkLicenseUnassignmentService.new(
      account: account,
      product_ids: product_ids,
      user_ids: user_ids
    ).call
  end

  # Delegate to query objects
  def self.products_with_license_info(account, only_with_active_subscriptions: true)
    ProductLicenseInfoQuery.new(
      account: account,
      only_with_active_subscriptions: only_with_active_subscriptions
    ).call
  end

  def self.users_with_active_products(account)
    UserActiveProductsQuery.new(account: account).call
  end
end
