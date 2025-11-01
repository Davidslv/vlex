# Query object responsible for mapping users to their active products
# Uses batch queries to avoid N+1 problems
class UserActiveProductsQuery
  def initialize(account:)
    @account = account
  end

  def call
    build_users_products_hash
  end

  private

  def build_users_products_hash
    users_products = {}

    assignments.each do |assignment|
      user_id = assignment.user_id
      users_products[user_id] ||= []
      users_products[user_id] << assignment.product
    end

    users_products
  end

  def assignments
    @assignments ||= LicenseAssignment
      .where(account: @account, product_id: active_product_ids)
      .includes(:user, :product)
  end

  def active_product_ids
    @active_product_ids ||= Subscription
      .where(account: @account)
      .active
      .pluck(:product_id)
      .uniq
  end
end

