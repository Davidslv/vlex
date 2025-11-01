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
    @license_assignments = LicenseAssignment.where(account: @account).includes(:user, :product)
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
    assignment_ids = params[:assignment_ids] || []

    # Convert to integers if they come as strings
    assignment_ids = assignment_ids.map(&:to_i).reject(&:zero?)

    if assignment_ids.empty?
      redirect_to account_license_assignments_path(@account),
                  alert: 'Please select at least one license assignment to remove.'
      return
    end

    result = LicenseAssignmentService.bulk_unassign(
      account: @account,
      assignment_ids: assignment_ids
    )

    if result[:success]
      redirect_to account_license_assignments_path(@account),
                  notice: "Successfully unassigned #{assignment_ids.count} license(s)."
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

