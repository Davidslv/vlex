class SubscriptionsController < ApplicationController
  before_action :set_account
  before_action :set_subscription, only: [:edit, :update, :destroy]
  before_action :set_products, only: [:new, :create, :edit, :update]

  def index
    # Ideally we would use a pagination gem here,
    # but for now we'll just get all subscriptions for this account
    # and order them by created_at in descending order
    @subscriptions = @account.subscriptions.order(created_at: :desc)
  end

  def new
    @subscription = @account.subscriptions.build
  end

  def create
    @subscription = @account.subscriptions.build(subscription_params)

    if @subscription.save
      redirect_to account_subscriptions_path(@account), notice: 'Subscription was successfully created.'
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @subscription.update(subscription_params)
      redirect_to account_subscriptions_path(@account), notice: 'Subscription was successfully updated.'
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @subscription.destroy
    redirect_to account_subscriptions_path(@account), notice: 'Subscription was successfully deleted.'
  end

  private

  def set_account
    @account = Account.find(params[:account_id])
  end

  def set_subscription
    @subscription = @account.subscriptions.find(params[:id])
  end

  def set_products
    @products = Product.all.order(:name)
  end

  def subscription_params
    params.require(:subscription).permit(:product_id, :number_of_licenses, :issued_at, :expires_at)
  end
end
