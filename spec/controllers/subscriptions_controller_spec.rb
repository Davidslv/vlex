require 'rails_helper'

RSpec.describe SubscriptionsController, type: :controller do
  let(:account) { Account.create!(name: 'Test Account') }
  let(:product) { Product.create!(name: 'Test Product', description: 'Test Description') }

  describe 'GET #index' do
    it 'returns a successful response' do
      get :index, params: { account_id: account.id }
      expect(response).to be_successful
    end

    it 'assigns the account to @account' do
      get :index, params: { account_id: account.id }
      expect(assigns(:account)).to eq(account)
    end

    it 'assigns subscriptions for the account to @subscriptions' do
      subscription1 = Subscription.create!(
        account: account,
        product: product,
        number_of_licenses: 5,
        issued_at: 1.month.ago,
        expires_at: 1.year.from_now
      )
      other_account = Account.create!(name: 'Other Account')
      other_subscription = Subscription.create!(
        account: other_account,
        product: product,
        number_of_licenses: 3,
        issued_at: 1.month.ago,
        expires_at: 1.year.from_now
      )

      get :index, params: { account_id: account.id }
      expect(assigns(:subscriptions)).to match_array([ subscription1 ])
      expect(assigns(:subscriptions)).not_to include(other_subscription)
    end
  end

  describe 'GET #new' do
    it 'returns a successful response' do
      get :new, params: { account_id: account.id }
      expect(response).to be_successful
    end

    it 'assigns the account to @account' do
      get :new, params: { account_id: account.id }
      expect(assigns(:account)).to eq(account)
    end

    it 'assigns all products to @products' do
      product1 = Product.create!(name: 'Product 1')
      product2 = Product.create!(name: 'Product 2')

      get :new, params: { account_id: account.id }
      expect(assigns(:products)).to match_array([ product1, product2 ])
    end

    it 'assigns a new subscription to @subscription' do
      get :new, params: { account_id: account.id }
      expect(assigns(:subscription)).to be_a_new(Subscription)
      expect(assigns(:subscription).account_id).to eq(account.id)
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

      it 'assigns the subscription to the correct account' do
        post :create, params: {
          account_id: account.id,
          subscription: {
            product_id: product.id,
            number_of_licenses: 10,
            issued_at: 1.month.ago,
            expires_at: 1.year.from_now
          }
        }
        expect(Subscription.last.account_id).to eq(account.id)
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

      it 'does not create a subscription without issued_at' do
        expect {
          post :create, params: {
            account_id: account.id,
            subscription: {
              product_id: product.id,
              number_of_licenses: 10,
              expires_at: 1.year.from_now
            }
          }
        }.not_to change(Subscription, :count)
      end

      it 'does not create a subscription without expires_at' do
        expect {
          post :create, params: {
            account_id: account.id,
            subscription: {
              product_id: product.id,
              number_of_licenses: 10,
              issued_at: 1.month.ago
            }
          }
        }.not_to change(Subscription, :count)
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
