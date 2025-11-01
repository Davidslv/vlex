require 'rails_helper'

RSpec.describe UsersController, type: :controller do
  let(:account) { Account.create!(name: 'Test Account') }

  describe 'GET #index' do
    it 'returns a successful response' do
      get :index, params: { account_id: account.id }
      expect(response).to be_successful
    end
  end

  describe 'GET #new' do
    it 'returns a successful response' do
      get :new, params: { account_id: account.id }
      expect(response).to be_successful
    end
  end

  describe 'POST #create' do
    context 'with valid parameters' do
      it 'creates a new user for the account' do
        expect {
          post :create, params: {
            account_id: account.id,
            user: { name: 'New User', email: 'newuser@example.com' }
          }
        }.to change(User, :count).by(1)
      end

      it 'redirects to the account users list' do
        post :create, params: {
          account_id: account.id,
          user: { name: 'New User', email: 'newuser@example.com' }
        }
        expect(response).to redirect_to(account_users_path(account))
      end
    end

    context 'with invalid parameters' do
      it 'does not create a new user without required fields' do
        expect {
          post :create, params: {
            account_id: account.id,
            user: { name: '', email: '' }
          }
        }.not_to change(User, :count)
      end

      it 'renders the new template on validation failure' do
        post :create, params: {
          account_id: account.id,
          user: { name: '', email: '' }
        }
        expect(response).to render_template(:new)
      end

      it 'shows error message for duplicate email' do
        User.create!(name: 'Existing User', email: 'duplicate@example.com', account: account)

        post :create, params: {
          account_id: account.id,
          user: { name: 'New User', email: 'duplicate@example.com' }
        }

        expect(assigns(:user).errors[:email]).to include('has already been taken')
        expect(response).to render_template(:new)
      end
    end
  end

  describe 'GET #edit' do
    let(:user) { User.create!(name: 'Test User', email: 'test@example.com', account: account) }

    it 'returns a successful response' do
      get :edit, params: { account_id: account.id, id: user.id }
      expect(response).to be_successful
    end

    it 'assigns the requested user to @user' do
      get :edit, params: { account_id: account.id, id: user.id }
      expect(assigns(:user)).to eq(user)
    end

    it 'ensures user belongs to account' do
      other_account = Account.create!(name: 'Other Account')
      other_user = User.create!(name: 'Other User', email: 'other@example.com', account: other_account)

      expect {
        get :edit, params: { account_id: account.id, id: other_user.id }
      }.to raise_error(ActiveRecord::RecordNotFound)
    end
  end

  describe 'PATCH #update' do
    let(:user) { User.create!(name: 'Test User', email: 'test@example.com', account: account) }

    context 'with valid parameters' do
      it 'updates the user' do
        patch :update, params: {
          account_id: account.id,
          id: user.id,
          user: { name: 'Updated User', email: 'updated@example.com' }
        }
        user.reload
        expect(user.name).to eq('Updated User')
        expect(user.email).to eq('updated@example.com')
      end

      it 'redirects to the users index' do
        patch :update, params: {
          account_id: account.id,
          id: user.id,
          user: { name: 'Updated User', email: 'updated@example.com' }
        }
        expect(response).to redirect_to(account_users_path(account))
      end
    end

    context 'with invalid parameters' do
      it 'does not update the user' do
        original_name = user.name
        patch :update, params: {
          account_id: account.id,
          id: user.id,
          user: { name: '', email: user.email }
        }
        user.reload
        expect(user.name).to eq(original_name)
      end

      it 'renders the edit template' do
        patch :update, params: {
          account_id: account.id,
          id: user.id,
          user: { name: '', email: user.email }
        }
        expect(response).to render_template(:edit)
      end

      it 'handles duplicate email' do
        other_user = User.create!(name: 'Other User', email: 'other@example.com', account: account)

        patch :update, params: {
          account_id: account.id,
          id: user.id,
          user: { name: user.name, email: 'other@example.com' }
        }

        expect(assigns(:user).errors[:email]).to include('has already been taken')
        expect(response).to render_template(:edit)
      end
    end
  end

  describe 'DELETE #destroy' do
    let!(:user) { User.create!(name: 'Test User', email: 'test@example.com', account: account) }

    it 'deletes the user' do
      expect {
        delete :destroy, params: { account_id: account.id, id: user.id }
      }.to change(User, :count).by(-1)
    end

    it 'redirects to the users index' do
      delete :destroy, params: { account_id: account.id, id: user.id }
      expect(response).to redirect_to(account_users_path(account))
    end

    context 'with associated license assignments' do
      let!(:license_assignment) do
        product = Product.create!(name: 'Test Product')
        LicenseAssignment.create!(
          account: account,
          user: user,
          product: product
        )
      end

      it 'deletes associated license assignments' do
        expect {
          delete :destroy, params: { account_id: account.id, id: user.id }
        }.to change(LicenseAssignment, :count).by(-1)
      end
    end

    it 'ensures user belongs to account' do
      other_account = Account.create!(name: 'Other Account')
      other_user = User.create!(name: 'Other User', email: 'other@example.com', account: other_account)

      expect {
        delete :destroy, params: { account_id: account.id, id: other_user.id }
      }.to raise_error(ActiveRecord::RecordNotFound)
    end
  end
end
