require 'rails_helper'

RSpec.describe AccountsController, type: :controller do
  describe 'GET #index' do
    it 'returns success' do
      get :index
      expect(response).to be_successful
    end

    it 'paginates accounts' do
      Account.create!(name: 'A1')
      Account.create!(name: 'A2')
      get :index
      expect(assigns(:accounts)).to be_present
      expect(assigns(:pagy)).to be_present
    end
  end

  describe 'POST #create' do
    it 'creates account' do
      expect {
        post :create, params: { account: { name: 'New' } }
      }.to change(Account, :count).by(1)
    end
  end

  describe 'PATCH #update' do
    let(:account) { Account.create!(name: 'Test') }
    it 'updates account' do
      patch :update, params: { id: account.id, account: { name: 'Updated' } }
      expect(account.reload.name).to eq('Updated')
    end
  end

  describe 'DELETE #destroy' do
    let!(:account) { Account.create!(name: 'Test') }
    it 'deletes account' do
      expect { delete :destroy, params: { id: account.id } }.to change(Account, :count).by(-1)
    end
  end
end
