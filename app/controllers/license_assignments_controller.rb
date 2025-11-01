class LicenseAssignmentsController < ApplicationController
  before_action :set_account

  def index
    # Quick bulk—assumes <50 products/users per account
    products = Product.joins(:subscriptions)
                      .where(subscriptions: { account: @account })
                      .where("subscriptions.issued_at <= ? AND subscriptions.expires_at > ?",
                             Time.current, Time.current)
                      .distinct

    @products = products.map do |p|
      sub = Subscription.where(account: @account, product: p).active.first
      total = sub&.number_of_licenses || 0
      used = LicenseAssignment.where(account: @account, product: p).count
      {
        product: p,
        total: total,
        used: used,
        available: [total - used, 0].max
      }
    end

    @users = @account.users.includes(:license_assignments).order(:name)
    @users_products = {}
    LicenseAssignment.where(account: @account)
                     .includes(:user, :product)
                     .each do |la|
      @users_products[la.user_id] ||= []
      @users_products[la.user_id] << la.product
    end
  end

  def create
    product_ids = params[:product_ids] || []
    user_ids = params[:user_ids] || []

    if product_ids.empty? || user_ids.empty?
      redirect_to account_license_assignments_path(@account),
                  alert: t("flash.select_product_and_user")
      return
    end

    users = User.where(id: user_ids, account: @account)
    errors = []
    success_count = 0

    product_ids.each do |pid|
      product = Product.find_by(id: pid)
      next unless product

      result = product.bulk_assign!(users, @account)
      if result[:success]
        success_count += result[:count]
      else
        errors.concat(result[:errors])
      end
    end

    if errors.empty?
      redirect_to account_license_assignments_path(@account),
                  notice: t("flash.licenses_assigned", count: success_count)
    else
      redirect_to account_license_assignments_path(@account),
                  alert: errors.join(", ")
    end
  end

  def bulk_destroy
    product_ids = params[:product_ids] || []
    user_ids = params[:user_ids] || []

    if product_ids.empty? || user_ids.empty?
      redirect_to account_license_assignments_path(@account),
                  alert: t("flash.select_product_and_user")
      return
    end

    assignments = LicenseAssignment.where(
      account: @account,
      product_id: product_ids,
      user_id: user_ids
    )

    count = assignments.count
    assignments.destroy_all

    redirect_to account_license_assignments_path(@account),
                notice: t("flash.licenses_unassigned", count: count)
  end

  private

  def set_account
    @account = Account.find(params[:account_id])
  end
end
