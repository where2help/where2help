require "rails_helper"

# Password hashes written by the Ruby 2.5 / Rails 5.2 / Devise 4.7 release
# (taken from a database that release populated, password "password").
# The authentication spec requires these accounts to keep signing in.
RSpec.describe "Sign-in with a password hashed by the previous release", type: :request do
  LEGACY_USER_HASH = "$2a$10$35qm8JR2ibEBBaHOJU3izetisakOWVF54G1qxYmRvPWRx2joAy06a".freeze
  LEGACY_NGO_HASH = "$2a$10$k1tjF5XvuL8.0Ya.2gXXhuSOsRjfgz/0WF26SAFP0RFe/jxGF14Ve".freeze

  it "signs in a volunteer and lands on the events index" do
    user = create(:user, email: "legacy-user@example.com")
    user.update_column(:encrypted_password, LEGACY_USER_HASH)

    post "/users/sign_in", params: { user: { email: user.email, password: "password" } }
    expect(URI(response.location).path).to eq("/")
    follow_redirect!
    expect(response).to have_http_status(200)
    expect(controller.current_user).to eq(user)
  end

  it "signs in an admin-confirmed NGO" do
    ngo = create(:ngo, :confirmed, email: "legacy-ngo@example.com")
    ngo.update_column(:encrypted_password, LEGACY_NGO_HASH)

    post "/ngos/sign_in", params: { ngo: { email: ngo.email, password: "password" } }
    expect(URI(response.location).path).to eq("/")
    follow_redirect!
    expect(response).to have_http_status(200)
    expect(controller.current_ngo).to eq(ngo)
  end

  it "rejects a wrong password for the same hash" do
    user = create(:user, email: "legacy-user2@example.com")
    user.update_column(:encrypted_password, LEGACY_USER_HASH)

    post "/users/sign_in", params: { user: { email: user.email, password: "wrong" } }
    expect(response).to have_http_status(:unprocessable_entity).or have_http_status(200)
    expect(controller.current_user).to be_nil
  end
end
