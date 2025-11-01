require 'rails_helper'

RSpec.describe AccountsController, type: :controller do
  describe 'GET #index' do
    it 'returns a successful response' do
      get :index
      expect(response).to be_successful
    end

    it 'assigns all accounts to @accounts' do
      account1 = Account.create!(name: 'Account 1')
      account2 = Account.create!(name: 'Account 2')
      get :index
      expect(assigns(:accounts)).to match_array([account1, account2])
    end
  end

  describe 'GET #show' do
    it 'returns a successful response' do
      account = Account.create!(name: 'Test Account')
      get :show, params: { id: account.id }
      expect(response).to be_successful
    end

    it 'assigns the requested account to @account' do
      account = Account.create!(name: 'Test Account')
      get :show, params: { id: account.id }
      expect(assigns(:account)).to eq(account)
    end
  end

  describe 'GET #new' do
    it 'returns a successful response' do
      get :new
      expect(response).to be_successful
    end

    it 'assigns a new account to @account' do
      get :new
      expect(assigns(:account)).to be_a_new(Account)
    end
  end

  describe 'POST #create' do
    context 'with valid parameters' do
      it 'creates a new account' do
        expect {
          post :create, params: { account: { name: 'New Account' } }
        }.to change(Account, :count).by(1)
      end

      it 'redirects to the account details page' do
        post :create, params: { account: { name: 'New Account' } }
        account = Account.last
        expect(response).to redirect_to(account_path(account))
      end
    end

    context 'with invalid parameters' do
      it 'does not create a new account' do
        expect {
          post :create, params: { account: { name: '' } }
        }.not_to change(Account, :count)
      end

      it 'renders the new template' do
        post :create, params: { account: { name: '' } }
        expect(response).to render_template(:new)
      end

      it 'assigns errors to @account' do
        post :create, params: { account: { name: '' } }
        expect(assigns(:account).errors).not_to be_empty
      end
    end
  end
end
