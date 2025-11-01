require 'rails_helper'

RSpec.describe SubscriptionsController, type: :controller do
  let(:account) { Account.create!(name: 'Test Account') }
  let(:product) { Product.create!(name: 'Test Product', description: 'Test Description') }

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
      it 'creates a new subscription for the account' do
        expect {
          post :create, params: {
            account_id: account.id,
            subscription: {
              product_id: product.id,
              number_of_licenses: 10,
              issued_at: 1.month.ago,
              expires_at: 1.year.from_now
            }
          }
        }.to change(Subscription, :count).by(1)
      end

      it 'redirects to the account subscriptions list' do
        post :create, params: {
          account_id: account.id,
          subscription: {
            product_id: product.id,
            number_of_licenses: 10,
            issued_at: 1.month.ago,
            expires_at: 1.year.from_now
          }
        }
        expect(response).to redirect_to(account_subscriptions_path(account))
      end
    end

    context 'with invalid parameters' do
      it 'does not create a subscription without required fields' do
        expect {
          post :create, params: {
            account_id: account.id,
            subscription: {
              product_id: nil,
              number_of_licenses: nil
            }
          }
        }.not_to change(Subscription, :count)
      end

      it 'does not create a subscription with negative number_of_licenses' do
        expect {
          post :create, params: {
            account_id: account.id,
            subscription: {
              product_id: product.id,
              number_of_licenses: -5
            }
          }
        }.not_to change(Subscription, :count)
      end

      it 'renders the new template on validation failure' do
        post :create, params: {
          account_id: account.id,
          subscription: {
            product_id: product.id,
            number_of_licenses: -5
          }
        }
        expect(response).to render_template(:new)
      end

      it 'assigns errors to @subscription' do
        post :create, params: {
          account_id: account.id,
          subscription: {
            product_id: product.id,
            number_of_licenses: -5
          }
        }
        expect(assigns(:subscription).errors).not_to be_empty
      end

      it 'does not create a subscription when expires_at is before issued_at' do
        expect {
          post :create, params: {
            account_id: account.id,
            subscription: {
              product_id: product.id,
              number_of_licenses: 10,
              issued_at: 1.year.from_now,
              expires_at: 1.month.ago
            }
          }
        }.not_to change(Subscription, :count)
      end

      it 'does not create a subscription when expires_at is in the past' do
        expect {
          post :create, params: {
            account_id: account.id,
            subscription: {
              product_id: product.id,
              number_of_licenses: 10,
              issued_at: 2.months.ago,
              expires_at: 1.month.ago
            }
          }
        }.not_to change(Subscription, :count)
      end
    end
  end
end
