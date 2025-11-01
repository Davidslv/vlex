require 'rails_helper'

RSpec.describe ProductsController, type: :controller do
  describe 'GET #index' do
    it 'returns a successful response' do
      get :index
      expect(response).to be_successful
    end

    it 'assigns all products to @products' do
      product1 = Product.create!(name: 'Product 1', description: 'Description 1')
      product2 = Product.create!(name: 'Product 2', description: 'Description 2')
      get :index
      expect(assigns(:products)).to match_array([ product1, product2 ])
    end
  end

  describe 'GET #show' do
    it 'returns a successful response' do
      product = Product.create!(name: 'Test Product', description: 'Test Description')
      get :show, params: { id: product.id }
      expect(response).to be_successful
    end

    it 'assigns the requested product to @product' do
      product = Product.create!(name: 'Test Product', description: 'Test Description')
      get :show, params: { id: product.id }
      expect(assigns(:product)).to eq(product)
    end
  end

  describe 'GET #new' do
    it 'returns a successful response' do
      get :new
      expect(response).to be_successful
    end

    it 'assigns a new product to @product' do
      get :new
      expect(assigns(:product)).to be_a_new(Product)
    end
  end

  describe 'POST #create' do
    context 'with valid parameters' do
      it 'creates a new product' do
        expect {
          post :create, params: { product: { name: 'New Product', description: 'Product Description' } }
        }.to change(Product, :count).by(1)
      end

      it 'redirects to the product details page' do
        post :create, params: { product: { name: 'New Product', description: 'Product Description' } }
        product = Product.last
        expect(response).to redirect_to(product_path(product))
      end
    end

    context 'with invalid parameters' do
      it 'does not create a new product without a name' do
        expect {
          post :create, params: { product: { name: '', description: 'Description' } }
        }.not_to change(Product, :count)
      end

      it 'renders the new template on validation failure' do
        post :create, params: { product: { name: '', description: 'Description' } }
        expect(response).to render_template(:new)
      end

      it 'assigns errors to @product' do
        post :create, params: { product: { name: '', description: 'Description' } }
        expect(assigns(:product).errors).not_to be_empty
      end
    end
  end

  describe 'GET #edit' do
    let(:product) { Product.create!(name: 'Test Product', description: 'Test Description') }

    it 'returns a successful response' do
      get :edit, params: { id: product.id }
      expect(response).to be_successful
    end

    it 'assigns the requested product to @product' do
      get :edit, params: { id: product.id }
      expect(assigns(:product)).to eq(product)
    end
  end

  describe 'PATCH #update' do
    let(:product) { Product.create!(name: 'Test Product', description: 'Test Description') }

    context 'with valid parameters' do
      it 'updates the product' do
        patch :update, params: { id: product.id, product: { name: 'Updated Product', description: 'Updated Description' } }
        product.reload
        expect(product.name).to eq('Updated Product')
        expect(product.description).to eq('Updated Description')
      end

      it 'redirects to the product show page' do
        patch :update, params: { id: product.id, product: { name: 'Updated Product', description: 'Updated Description' } }
        expect(response).to redirect_to(product_path(product))
      end

      it 'shows a success notice' do
        patch :update, params: { id: product.id, product: { name: 'Updated Product', description: 'Updated Description' } }
        expect(flash[:notice]).to eq(I18n.t('flash.product_updated'))
      end
    end

    context 'with invalid parameters' do
      it 'does not update the product' do
        original_name = product.name
        patch :update, params: { id: product.id, product: { name: '', description: product.description } }
        product.reload
        expect(product.name).to eq(original_name)
      end

      it 'renders the edit template' do
        patch :update, params: { id: product.id, product: { name: '', description: product.description } }
        expect(response).to render_template(:edit)
      end

      it 'assigns errors to @product' do
        patch :update, params: { id: product.id, product: { name: '', description: product.description } }
        expect(assigns(:product).errors).not_to be_empty
      end
    end
  end

  describe 'DELETE #destroy' do
    let!(:product) { Product.create!(name: 'Test Product', description: 'Test Description') }

    it 'deletes the product' do
      expect {
        delete :destroy, params: { id: product.id }
      }.to change(Product, :count).by(-1)
    end

    it 'redirects to the products index' do
      delete :destroy, params: { id: product.id }
      expect(response).to redirect_to(products_path)
    end

    it 'shows a success notice' do
      delete :destroy, params: { id: product.id }
      expect(flash[:notice]).to eq(I18n.t('flash.product_deleted'))
    end

    context 'with associated records' do
      let(:account) { Account.create!(name: 'Test Account') }
      let!(:subscription) do
        Subscription.create!(
          account: account,
          product: product,
          number_of_licenses: 10,
          issued_at: 1.month.ago,
          expires_at: 1.year.from_now
        )
      end
      let!(:license_assignment) do
        user = User.create!(name: 'Test User', email: 'test@example.com', account: account)
        LicenseAssignment.create!(
          account: account,
          user: user,
          product: product
        )
      end

      it 'deletes associated subscriptions' do
        expect {
          delete :destroy, params: { id: product.id }
        }.to change(Subscription, :count).by(-1)
      end

      it 'deletes associated license assignments' do
        expect {
          delete :destroy, params: { id: product.id }
        }.to change(LicenseAssignment, :count).by(-1)
      end
    end
  end
end
