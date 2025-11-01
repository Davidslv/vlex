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
      expect(assigns(:products)).to match_array([product1, product2])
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
end
