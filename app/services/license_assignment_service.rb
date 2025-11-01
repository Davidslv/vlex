# Facade/Adapter class for backward compatibility
# This allows gradual migration without breaking existing code
class LicenseAssignmentService
  def self.available_licenses_for_product(account, product)
    LicenseAvailabilityQuery.new(account: account, product: product).available_licenses
  end

  def self.total_licenses_for_product(account, product)
    LicenseAvailabilityQuery.new(account: account, product: product).total_licenses
  end

  def self.used_licenses_for_product(account, product)
    LicenseAvailabilityQuery.new(account: account, product: product).used_licenses
  end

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
