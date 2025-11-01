class LicenseAssignmentsController < ApplicationController
  before_action :set_account

  def index
    # Get all products with license info
    products_with_licenses = Product.all.map do |product|
      total = LicenseAssignmentService.total_licenses_for_product(@account, product)
      used = LicenseAssignmentService.used_licenses_for_product(@account, product)
      available = LicenseAssignmentService.available_licenses_for_product(@account, product)

      {
        product: product,
        total: total,
        used: used,
        available: available
      }
    end

    @products = products_with_licenses.select { |p| p[:total] > 0 } # Only show products with active subscriptions
    @users = @account.users.order(:name)
  end

  def create
    product_ids = params[:product_ids] || []
    user_ids = params[:user_ids] || []

    if product_ids.empty? || user_ids.empty?
      redirect_to account_license_assignments_path(@account),
                  alert: 'Please select at least one product and one user.'
      return
    end

    result = LicenseAssignmentService.bulk_assign(
      account: @account,
      product_ids: product_ids,
      user_ids: user_ids
    )

    if result[:success]
      redirect_to account_license_assignments_path(@account),
                  notice: 'Licenses assigned successfully.'
    else
      redirect_to account_license_assignments_path(@account),
                  alert: result[:errors].join(', ')
    end
  end

  def bulk_destroy
    product_ids = params[:product_ids] || []
    user_ids = params[:user_ids] || []

    if product_ids.empty? || user_ids.empty?
      redirect_to account_license_assignments_path(@account),
                  alert: 'Please select at least one product and one user.'
      return
    end

    result = LicenseAssignmentService.bulk_unassign(
      account: @account,
      product_ids: product_ids,
      user_ids: user_ids
    )

    if result[:success]
      redirect_to account_license_assignments_path(@account),
                  notice: "Successfully unassigned #{result[:count]} license(s)."
    else
      redirect_to account_license_assignments_path(@account),
                  alert: result[:errors].join(', ')
    end
  end

  private

  def set_account
    @account = Account.find(params[:account_id])
  end
end

