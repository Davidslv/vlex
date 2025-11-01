class LicenseAssignmentsController < ApplicationController
  before_action :set_account

  def index
    @products = LicenseAssignmentService.products_with_license_info(@account)
    @users = @account.users.includes(:license_assignments).order(:name)
    @users_active_products = LicenseAssignmentService.users_with_active_products(@account)
  end

  def create
    product_ids = params[:product_ids] || []
    user_ids = params[:user_ids] || []

    if product_ids.empty? || user_ids.empty?
      redirect_to account_license_assignments_path(@account),
                  alert: t('flash.select_product_and_user')
      return
    end

    result = LicenseAssignmentService.bulk_assign(
      account: @account,
      product_ids: product_ids,
      user_ids: user_ids
    )

    if result[:success]
      redirect_to account_license_assignments_path(@account),
                  notice: t('flash.licenses_assigned')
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
                  alert: t('flash.select_product_and_user')
      return
    end

    result = LicenseAssignmentService.bulk_unassign(
      account: @account,
      product_ids: product_ids,
      user_ids: user_ids
    )

    if result[:success]
      redirect_to account_license_assignments_path(@account),
                  notice: t('flash.licenses_unassigned', count: result[:count])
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

