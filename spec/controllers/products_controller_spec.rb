require 'rails_helper'

RSpec.describe ProductsController, type: :controller do
  describe 'GET #index' do
    it 'returns success' do
      get :index
      expect(response).to be_successful
    end

    it 'paginates products' do
      Product.create!(name: 'P1')
      get :index
      expect(assigns(:products)).to be_present
      expect(assigns(:pagy)).to be_present
    end
  end

  describe 'POST #create' do
    it 'creates product' do
      expect {
        post :create, params: { product: { name: 'New', description: 'Desc' } }
      }.to change(Product, :count).by(1)
    end
  end

  describe 'PATCH #update' do
    let(:product) { Product.create!(name: 'Test') }
    it 'updates product' do
      patch :update, params: { id: product.id, product: { name: 'Updated' } }
      expect(product.reload.name).to eq('Updated')
    end
  end

  describe 'DELETE #destroy' do
    let!(:product) { Product.create!(name: 'Test') }
    it 'deletes product' do
      expect { delete :destroy, params: { id: product.id } }.to change(Product, :count).by(-1)
    end
  end
end
