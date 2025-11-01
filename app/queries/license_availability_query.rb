# Query object responsible for calculating license availability for a product
# Follows Single Responsibility Principle - only handles availability calculations
class LicenseAvailabilityQuery
  def initialize(account:, product:)
    @account = account
    @product = product
  end

  def total_licenses
    Subscription
      .where(account: @account, product: @product)
      .active
      .sum(:number_of_licenses)
  end

  def used_licenses
    LicenseAssignment
      .where(account: @account, product: @product)
      .count
  end

  def available_licenses
    [total_licenses - used_licenses, 0].max
  end

  # Convenience method that returns all three values
  def call
    {
      total: total_licenses,
      used: used_licenses,
      available: available_licenses
    }
  end
end

