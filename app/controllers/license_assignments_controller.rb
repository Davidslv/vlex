class LicenseAssignmentsController < ApplicationController
  before_action :set_account

  def index
    subscription_totals = Subscription
      .where(account: @account)
      .active
      .group(:product_id)
      .sum(:number_of_licenses)

    assignment_counts = LicenseAssignment
      .where(account: @account)
      .group(:product_id)
      .count

    product_ids = subscription_totals.keys
    products = Product.where(id: product_ids).index_by(&:id)

    @products = product_ids.map do |product_id|
      product = products[product_id]
      total = subscription_totals[product_id] || 0
      used = assignment_counts[product_id] || 0
      {
        product: product,
        total: total,
        used: used,
        available: [total - used, 0].max
      }
    end

    @users = @account.users.includes(:license_assignments).order(:name)

    active_product_ids = @account.subscriptions.active.pluck(:product_id).uniq
    @users_products = {}
    LicenseAssignment
      .where(account: @account, product_id: active_product_ids)
      .includes(:user, :product)
      .each do |assignment|
        @users_products[assignment.user_id] ||= []
        @users_products[assignment.user_id] << assignment.product
      end
  end

  def create
    result = BulkLicenseAssignmentService.new(
      account: @account,
      product_ids: params[:product_ids] || [],
      user_ids: params[:user_ids] || []
    ).call

    if result[:success]
      redirect_to account_license_assignments_path(@account),
                  notice: t("flash.licenses_assigned", count: result[:count])
    else
      redirect_to account_license_assignments_path(@account),
                  alert: result[:errors].join(", ")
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
