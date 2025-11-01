require 'rails_helper'

RSpec.describe LicenseAssignmentsController, type: :controller do
  let(:account) { Account.create!(name: 'Test Account') }
  let(:product) { Product.create!(name: 'Product 1') }
  let(:user) { User.create!(name: 'User 1', email: 'user1@example.com', account: account) }

  describe 'GET #index' do
    it 'returns success' do
      get :index, params: { account_id: account.id }
      expect(response).to be_successful
    end

    it 'assigns products with license info' do
      Subscription.create!(account: account, product: product, number_of_licenses: 10,
                          issued_at: 1.month.ago, expires_at: 1.year.from_now)
      get :index, params: { account_id: account.id }
      expect(assigns(:products)).to be_present
      expect(assigns(:products).first[:product]).to eq(product)
    end
  end

  describe 'POST #create' do
    before do
      Subscription.create!(account: account, product: product, number_of_licenses: 10,
                           issued_at: 1.month.ago, expires_at: 1.year.from_now)
    end

    it 'creates license assignments' do
      expect {
        post :create, params: {
          account_id: account.id,
          product_ids: [ product.id ],
          user_ids: [ user.id ]
        }
      }.to change(LicenseAssignment, :count).by(1)
    end

    it 'redirects with error when no selection' do
      post :create, params: {
        account_id: account.id,
        product_ids: [],
        user_ids: []
      }
      expect(response).to redirect_to(account_license_assignments_path(account))
      expect(flash[:alert]).to be_present
    end
  end

  describe 'DELETE #bulk_destroy' do
    before do
      Subscription.create!(account: account, product: product, number_of_licenses: 10,
                           issued_at: 1.month.ago, expires_at: 1.year.from_now)
      LicenseAssignment.create!(account: account, user: user, product: product)
    end

    it 'deletes assignments' do
      expect {
        delete :bulk_destroy, params: {
          account_id: account.id,
          product_ids: [ product.id ],
          user_ids: [ user.id ]
        }
      }.to change(LicenseAssignment, :count).by(-1)
    end
  end
end
