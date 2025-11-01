class AccountsController < ApplicationController
  before_action :set_account, only: [:show]

  def index
    # Ideally we would use a pagination gem here,
    # but for now we'll just get all accounts
    # and order them by created_at in descending order
    @accounts = Account.all.order(created_at: :desc)
  end

  def show
  end

  def new
    @account = Account.new
  end

  def create
    @account = Account.new(account_params)

    if @account.save
      redirect_to @account, notice: 'Account was successfully created.'
    else
      render :new, status: :unprocessable_entity
    end
  end

  private

  def set_account
    @account = Account.find(params[:id])
  end

  def account_params
    params.require(:account).permit(:name)
  end
end
