require 'rails_helper'

RSpec.describe AccountsController, type: :controller do
  describe 'GET #index' do
    it 'returns a successful response' do
      get :index
      expect(response).to be_successful
    end

    it 'assigns paginated accounts to @accounts' do
      account1 = Account.create!(name: 'Account 1')
      account2 = Account.create!(name: 'Account 2')
      get :index
      expect(assigns(:accounts)).to include(account1, account2)
      expect(assigns(:pagy)).to be_present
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

  describe 'GET #edit' do
    let(:account) { Account.create!(name: 'Test Account') }

    it 'returns a successful response' do
      get :edit, params: { id: account.id }
      expect(response).to be_successful
    end

    it 'assigns the requested account to @account' do
      get :edit, params: { id: account.id }
      expect(assigns(:account)).to eq(account)
    end
  end

  describe 'PATCH #update' do
    let(:account) { Account.create!(name: 'Test Account') }

    context 'with valid parameters' do
      it 'updates the account' do
        patch :update, params: { id: account.id, account: { name: 'Updated Account' } }
        account.reload
        expect(account.name).to eq('Updated Account')
      end

      it 'redirects to the account show page' do
        patch :update, params: { id: account.id, account: { name: 'Updated Account' } }
        expect(response).to redirect_to(account_path(account))
      end

      it 'shows a success notice' do
        patch :update, params: { id: account.id, account: { name: 'Updated Account' } }
        expect(flash[:notice]).to eq(I18n.t('flash.account_updated'))
      end
    end

    context 'with invalid parameters' do
      it 'does not update the account' do
        original_name = account.name
        patch :update, params: { id: account.id, account: { name: '' } }
        account.reload
        expect(account.name).to eq(original_name)
      end

      it 'renders the edit template' do
        patch :update, params: { id: account.id, account: { name: '' } }
        expect(response).to render_template(:edit)
      end

      it 'assigns errors to @account' do
        patch :update, params: { id: account.id, account: { name: '' } }
        expect(assigns(:account).errors).not_to be_empty
      end
    end
  end

  describe 'DELETE #destroy' do
    let!(:account) { Account.create!(name: 'Test Account') }

    it 'deletes the account' do
      expect {
        delete :destroy, params: { id: account.id }
      }.to change(Account, :count).by(-1)
    end

    it 'redirects to the accounts index' do
      delete :destroy, params: { id: account.id }
      expect(response).to redirect_to(accounts_path)
    end

    it 'shows a success notice' do
      delete :destroy, params: { id: account.id }
      expect(flash[:notice]).to eq(I18n.t('flash.account_deleted'))
    end

    context 'with associated records' do
      let!(:user) { User.create!(name: 'Test User', email: 'test@example.com', account: account) }
      let!(:subscription) do
        product = Product.create!(name: 'Test Product')
        Subscription.create!(
          account: account,
          product: product,
          number_of_licenses: 10,
          issued_at: 1.month.ago,
          expires_at: 1.year.from_now
        )
      end

      it 'deletes associated users' do
        expect {
          delete :destroy, params: { id: account.id }
        }.to change(User, :count).by(-1)
      end

      it 'deletes associated subscriptions' do
        expect {
          delete :destroy, params: { id: account.id }
        }.to change(Subscription, :count).by(-1)
      end
    end
  end
end
