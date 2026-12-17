# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Authentication API' do
  def user_params
    {
      email: 'alice@example.com',
      password: 'foobarbaz',
      password_confirmation: 'foobarbaz'
    }
  end

  after(:all) do
    User.delete_all
  end

  context 'without an account' do
    describe 'POST /sign-up' do
      it 'creates a new user' do
        post '/sign-up', params: { credentials: user_params }

        expect(response).to be_success

        parsed_response = JSON.parse(response.body)
        expect(
          parsed_response['user']['email']
        ).to eq(user_params[:email])
      end
    end
  end

  context 'with an account' do
    before(:all) do
      post '/sign-up', params: { credentials: user_params }
    end

    describe 'POST /sign-in' do
      it 'returns a token' do
        post '/sign-in', params: { credentials: user_params }

        expect(response).to be_success

        parsed_response = JSON.parse(response.body)
        expect(
          parsed_response['user']['email']
        ).to eq(user_params[:email])
        expect(
          parsed_response['user']['token']
        ).not_to be_empty
      end
    end
  end

  context 'while signed in' do
    def headers
      {
        'HTTP_AUTHORIZATION' => "Token token=#{@token}"
      }
    end

    before(:each) do
      post '/sign-up', params: { credentials: user_params }
      post '/sign-in', params: { credentials: user_params }

      @token = JSON.parse(response.body)['user']['token']
      @user_id = JSON.parse(response.body)['user']['id']
    end

    describe 'Authentication token security' do
      it 'does not rotate the token after a failed login' do
        user = User.find(@user_id)
        original_token = user.token

        post '/sign-in', params: {
          credentials: user_params.merge(password: 'incorrect-password')
        }

        expect(response).to have_http_status(:unauthorized)
        expect(user.reload.token).to eq(original_token)
      end

      it 'rotates the token after a successful login' do
        user = User.find(@user_id)
        original_token = user.token

        post '/sign-in', params: { credentials: user_params }

        expect(response).to have_http_status(:ok)
        expect(user.reload.token).not_to eq(original_token)
      end

      it 'rejects an expired token without rotating it' do
        user = User.find(@user_id)
        original_token = user.token

        user.update_columns(updated_at: 8.days.ago)

        get '/workouts', headers: headers

        expect(response).to have_http_status(:unauthorized)
        expect(user.reload.token).to eq(original_token)
      end

      it 'does not rotate an expired token when reading a user' do
        user = User.find(@user_id)
        original_token = user.token

        user.update_columns(updated_at: 8.days.ago)

        retrieved_user = User.find(@user_id)

        expect(retrieved_user.token).to eq(original_token)
        expect(retrieved_user.updated_at).to be < 7.days.ago
      end
    end

    describe 'PATCH /change-password/' do
      def new_password_params
        {
          old: 'foobarbaz',
          new: 'foobarbazqux'
        }
      end

      it 'changes password' do
        patch '/change-password/',
              params: { passwords: new_password_params },
              headers: headers

        expect(response).to be_success
        expect(response.body).to be_empty
      end
    end

    describe 'DELETE /sign-out/' do
      it 'is successful' do
        delete '/sign-out/', headers: headers

        expect(response).to be_success
        expect(response.body).to be_empty
      end

      it 'expires the token' do
        delete '/sign-out/', headers: headers
        delete '/sign-out/', headers: headers

        expect(response).not_to be_success
      end
    end
  end
end
