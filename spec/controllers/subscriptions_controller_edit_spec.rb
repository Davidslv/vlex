require 'rails_helper'

RSpec.describe SubscriptionsController, type: :controller do
  let(:account) { Account.create!(name: 'Test Account') }
  let(:product) { Product.create!(name: 'Test Product', description: 'Test Description') }
  let(:subscription) do
    Subscription.create!(
      account: account,
      product: product,
      number_of_licenses: 5,
      issued_at: 1.month.ago,
      expires_at: 1.year.from_now
    )
  end

  describe 'GET #edit' do
    it 'returns a successful response' do
      get :edit, params: { account_id: account.id, id: subscription.id }
      expect(response).to be_successful
    end

    it 'assigns the account to @account' do
      get :edit, params: { account_id: account.id, id: subscription.id }
      expect(assigns(:account)).to eq(account)
    end

    it 'assigns the subscription to @subscription' do
      get :edit, params: { account_id: account.id, id: subscription.id }
      expect(assigns(:subscription)).to eq(subscription)
    end

    it 'assigns all products to @products' do
      product1 = Product.create!(name: 'Product 1')
      product2 = Product.create!(name: 'Product 2')

      get :edit, params: { account_id: account.id, id: subscription.id }
      expect(assigns(:products)).to match_array([ product, product1, product2 ])
    end
  end

  describe 'PATCH #update' do
    context 'with valid parameters' do
      it 'updates the subscription' do
        new_product = Product.create!(name: 'New Product')
        patch :update, params: {
          account_id: account.id,
          id: subscription.id,
          subscription: {
            product_id: new_product.id,
            number_of_licenses: 10,
            issued_at: 2.months.ago,
            expires_at: 2.years.from_now
          }
        }
        subscription.reload
        expect(subscription.product_id).to eq(new_product.id)
        expect(subscription.number_of_licenses).to eq(10)
      end

      it 'redirects to the account subscriptions list' do
        patch :update, params: {
          account_id: account.id,
          id: subscription.id,
          subscription: {
            product_id: product.id,
            number_of_licenses: 10,
            issued_at: 2.months.ago,
            expires_at: 2.years.from_now
          }
        }
        expect(response).to redirect_to(account_subscriptions_path(account))
      end
    end

    context 'with invalid parameters' do
      it 'does not update subscription with invalid data' do
        original_licenses = subscription.number_of_licenses
        patch :update, params: {
          account_id: account.id,
          id: subscription.id,
          subscription: {
            product_id: product.id,
            number_of_licenses: nil
          }
        }
        subscription.reload
        expect(subscription.number_of_licenses).to eq(original_licenses)
      end

      it 'renders the edit template on validation failure' do
        patch :update, params: {
          account_id: account.id,
          id: subscription.id,
          subscription: {
            product_id: product.id,
            number_of_licenses: nil
          }
        }
        expect(response).to render_template(:edit)
      end

      it 'does not update subscription when expires_at is before issued_at' do
        original_expires_at = subscription.expires_at
        patch :update, params: {
          account_id: account.id,
          id: subscription.id,
          subscription: {
            product_id: product.id,
            number_of_licenses: 10,
            issued_at: 1.year.from_now,
            expires_at: 1.month.ago
          }
        }
        subscription.reload
        expect(subscription.expires_at).to eq(original_expires_at)
        expect(assigns(:subscription).errors[:expires_at]).to be_present
      end

      it 'does not update subscription when expires_at is in the past' do
        original_expires_at = subscription.expires_at
        patch :update, params: {
          account_id: account.id,
          id: subscription.id,
          subscription: {
            product_id: product.id,
            number_of_licenses: 10,
            issued_at: 2.months.ago,
            expires_at: 1.month.ago
          }
        }
        subscription.reload
        expect(subscription.expires_at).to eq(original_expires_at)
        expect(assigns(:subscription).errors[:expires_at]).to include('must be in the future')
      end
    end
  end

  describe 'DELETE #destroy' do
    it 'deletes the subscription' do
      subscription_to_delete = Subscription.create!(
        account: account,
        product: product,
        number_of_licenses: 3,
        issued_at: 1.month.ago,
        expires_at: 1.year.from_now
      )
      expect {
        delete :destroy, params: { account_id: account.id, id: subscription_to_delete.id }
      }.to change(Subscription, :count).by(-1)
    end

    it 'redirects to the account subscriptions list' do
      subscription_to_delete = Subscription.create!(
        account: account,
        product: product,
        number_of_licenses: 3,
        issued_at: 1.month.ago,
        expires_at: 1.year.from_now
      )
      delete :destroy, params: { account_id: account.id, id: subscription_to_delete.id }
      expect(response).to redirect_to(account_subscriptions_path(account))
    end
  end
end
