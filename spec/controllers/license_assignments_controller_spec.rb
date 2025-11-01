require 'rails_helper'

RSpec.describe LicenseAssignmentsController, type: :controller do
  let(:account) { Account.create!(name: 'Test Account') }
  let(:product) { Product.create!(name: 'Product 1') }
  let(:user) { User.create!(name: 'User 1', email: 'user1@example.com', account: account) }

  describe 'GET #index' do
    it 'returns a successful response' do
      get :index, params: { account_id: account.id }
      expect(response).to be_successful
    end

    it 'assigns the account to @account' do
      get :index, params: { account_id: account.id }
      expect(assigns(:account)).to eq(account)
    end

    it 'calls LicenseAssignmentService.products_with_license_info' do
      expect(LicenseAssignmentService).to receive(:products_with_license_info).with(account).and_return([])
      get :index, params: { account_id: account.id }
      expect(assigns(:products)).to eq([])
    end

    it 'assigns products from service to @products' do
      subscription = Subscription.create!(
        account: account,
        product: product,
        number_of_licenses: 10,
        issued_at: 1.month.ago,
        expires_at: 1.year.from_now
      )

      get :index, params: { account_id: account.id }
      products = assigns(:products)
      expect(products).to be_an(Array)
      expect(products.first[:product]).to eq(product)
    end

    it 'assigns users for the account to @users, ordered by name' do
      user1 = User.create!(name: 'Zebra User', email: 'zebra@example.com', account: account)
      user2 = User.create!(name: 'Alpha User', email: 'alpha@example.com', account: account)
      other_account = Account.create!(name: 'Other Account')
      other_user = User.create!(name: 'Other User', email: 'other@example.com', account: other_account)

      get :index, params: { account_id: account.id }
      users = assigns(:users)
      expect(users).to eq([ user2, user1 ]) # Ordered by name: Alpha, Zebra
      expect(users).not_to include(other_user)
    end
  end

  describe 'POST #create' do
    let(:subscription) do
      Subscription.create!(
        account: account,
        product: product,
        number_of_licenses: 10,
        issued_at: 1.month.ago,
        expires_at: 1.year.from_now
      )
    end

    before { subscription }

    context 'with valid parameters' do
      let!(:subscription) do
        Subscription.create!(
          account: account,
          product: product,
          number_of_licenses: 10,
          issued_at: 1.month.ago,
          expires_at: 1.year.from_now
        )
      end

      it 'calls LicenseAssignmentService.bulk_assign with correct parameters' do
        expect(LicenseAssignmentService).to receive(:bulk_assign).with(
          account: account,
          product_ids: [ product.id.to_s ],
          user_ids: [ user.id.to_s ]
        ).and_return({ success: true, errors: [] })

        post :create, params: {
          account_id: account.id,
          product_ids: [ product.id ],
          user_ids: [ user.id ]
        }
      end

      it 'redirects with success notice when assignment succeeds' do
        allow(LicenseAssignmentService).to receive(:bulk_assign).and_return({ success: true, errors: [] })

        post :create, params: {
          account_id: account.id,
          product_ids: [ product.id ],
          user_ids: [ user.id ]
        }

        expect(response).to redirect_to(account_license_assignments_path(account))
        expect(flash[:notice]).to eq('Licenses assigned successfully.')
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
    end

    context 'with invalid parameters' do
      it 'redirects with error when product_ids is empty' do
        post :create, params: {
          account_id: account.id,
          product_ids: [],
          user_ids: [ user.id ]
        }

        expect(response).to redirect_to(account_license_assignments_path(account))
        expect(flash[:alert]).to eq('Please select at least one product and one user.')
      end

      it 'redirects with error when user_ids is empty' do
        post :create, params: {
          account_id: account.id,
          product_ids: [ product.id ],
          user_ids: []
        }

        expect(response).to redirect_to(account_license_assignments_path(account))
        expect(flash[:alert]).to eq('Please select at least one product and one user.')
      end

      it 'redirects with error when both are empty' do
        post :create, params: {
          account_id: account.id,
          product_ids: [],
          user_ids: []
        }

        expect(response).to redirect_to(account_license_assignments_path(account))
        expect(flash[:alert]).to eq('Please select at least one product and one user.')
      end

      it 'redirects with service errors when assignment fails' do
        allow(LicenseAssignmentService).to receive(:bulk_assign).and_return({
          success: false,
          errors: [ 'Insufficient licenses available' ]
        })

        post :create, params: {
          account_id: account.id,
          product_ids: [ product.id ],
          user_ids: [ user.id ]
        }

        expect(response).to redirect_to(account_license_assignments_path(account))
        expect(flash[:alert]).to eq('Insufficient licenses available')
      end

      it 'does not create assignments when validation fails' do
        allow(LicenseAssignmentService).to receive(:bulk_assign).and_return({
          success: false,
          errors: [ 'Some error' ]
        })

        expect {
          post :create, params: {
            account_id: account.id,
            product_ids: [ product.id ],
            user_ids: [ user.id ]
          }
        }.not_to change(LicenseAssignment, :count)
      end
    end
  end

  describe 'DELETE #bulk_destroy' do
    let(:subscription) do
      Subscription.create!(
        account: account,
        product: product,
        number_of_licenses: 10,
        issued_at: 1.month.ago,
        expires_at: 1.year.from_now
      )
    end
    let(:assignment) do
      LicenseAssignment.create!(
        account: account,
        user: user,
        product: product
      )
    end

    before { subscription }

    context 'with valid parameters' do
      before { assignment }

      it 'calls LicenseAssignmentService.bulk_unassign with correct parameters' do
        expect(LicenseAssignmentService).to receive(:bulk_unassign).with(
          account: account,
          product_ids: [ product.id.to_s ],
          user_ids: [ user.id.to_s ]
        ).and_return({ success: true, errors: [], count: 1 })

        delete :bulk_destroy, params: {
          account_id: account.id,
          product_ids: [ product.id ],
          user_ids: [ user.id ]
        }
      end

      it 'redirects with success notice when unassignment succeeds' do
        allow(LicenseAssignmentService).to receive(:bulk_unassign).and_return({
          success: true,
          errors: [],
          count: 1
        })

        delete :bulk_destroy, params: {
          account_id: account.id,
          product_ids: [ product.id ],
          user_ids: [ user.id ]
        }

        expect(response).to redirect_to(account_license_assignments_path(account))
        expect(flash[:notice]).to eq('Successfully unassigned 1 license(s).')
      end

      it 'deletes license assignments' do
        assignment
        expect {
          delete :bulk_destroy, params: {
            account_id: account.id,
            product_ids: [ product.id ],
            user_ids: [ user.id ]
          }
        }.to change(LicenseAssignment, :count).by(-1)
      end

      it 'shows correct count in notice message' do
        user2 = User.create!(name: 'User 2', email: 'user2@example.com', account: account)
        assignment2 = LicenseAssignment.create!(
          account: account,
          user: user2,
          product: product
        )

        delete :bulk_destroy, params: {
          account_id: account.id,
          product_ids: [ product.id ],
          user_ids: [ user.id, user2.id ]
        }

        expect(flash[:notice]).to eq('Successfully unassigned 2 license(s).')
      end
    end

    context 'with invalid parameters' do
      it 'redirects with error when product_ids is empty' do
        delete :bulk_destroy, params: {
          account_id: account.id,
          product_ids: [],
          user_ids: [ user.id ]
        }

        expect(response).to redirect_to(account_license_assignments_path(account))
        expect(flash[:alert]).to eq('Please select at least one product and one user.')
      end

      it 'redirects with error when user_ids is empty' do
        delete :bulk_destroy, params: {
          account_id: account.id,
          product_ids: [ product.id ],
          user_ids: []
        }

        expect(response).to redirect_to(account_license_assignments_path(account))
        expect(flash[:alert]).to eq('Please select at least one product and one user.')
      end

      it 'redirects with error when both are empty' do
        delete :bulk_destroy, params: {
          account_id: account.id,
          product_ids: [],
          user_ids: []
        }

        expect(response).to redirect_to(account_license_assignments_path(account))
        expect(flash[:alert]).to eq('Please select at least one product and one user.')
      end

      it 'redirects with service errors when unassignment fails' do
        allow(LicenseAssignmentService).to receive(:bulk_unassign).and_return({
          success: false,
          errors: [ 'No matching license assignments found' ]
        })

        delete :bulk_destroy, params: {
          account_id: account.id,
          product_ids: [ product.id ],
          user_ids: [ user.id ]
        }

        expect(response).to redirect_to(account_license_assignments_path(account))
        expect(flash[:alert]).to eq('No matching license assignments found')
      end

      it 'does not delete assignments when service returns error' do
        assignment
        allow(LicenseAssignmentService).to receive(:bulk_unassign).and_return({
          success: false,
          errors: [ 'No matching license assignments found' ]
        })

        expect {
          delete :bulk_destroy, params: {
            account_id: account.id,
            product_ids: [ product.id ],
            user_ids: [ user.id ]
          }
        }.not_to change(LicenseAssignment, :count)
      end
    end
  end
end
