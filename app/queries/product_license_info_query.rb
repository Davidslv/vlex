# Query object responsible for aggregating license information for all products
# Uses batch queries to avoid N+1 problems
class ProductLicenseInfoQuery
  def initialize(account:, only_with_active_subscriptions: true)
    @account = account
    @only_with_active_subscriptions = only_with_active_subscriptions
  end

  def call
    products_with_licenses = Product.all.map do |product|
      {
        product: product,
        total: subscription_totals[product.id] || 0,
        used: assignment_counts[product.id] || 0,
        available: calculate_available(product.id)
      }
    end

    if @only_with_active_subscriptions
      products_with_licenses.select { |p| p[:total] > 0 }
    else
      products_with_licenses
    end
  end

  private

  def subscription_totals
    @subscription_totals ||= Subscription
      .where(account: @account)
      .active
      .group(:product_id)
      .sum(:number_of_licenses)
  end

  def assignment_counts
    @assignment_counts ||= LicenseAssignment
      .where(account: @account)
      .group(:product_id)
      .count
  end

  def calculate_available(product_id)
    total = subscription_totals[product_id] || 0
    used = assignment_counts[product_id] || 0
    [total - used, 0].max
  end
end

