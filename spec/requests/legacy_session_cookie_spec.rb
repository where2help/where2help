require "rails_helper"

# Rails 7.0 switched the cookie key generator from SHA1 to SHA256, so session
# cookies issued before the upgrade can no longer be decrypted. The
# authentication spec requires that such a visitor is simply asked to sign in
# again, without an error.
RSpec.describe "Session cookie from before the upgrade", type: :request do
  let(:user) { create(:user) }
  let(:cookie_name) { "_where2help_session" }

  def session_cookie(digest)
    generator = ActiveSupport::KeyGenerator.new(Rails.application.secret_key_base, iterations: 1000, hash_digest_class: digest)
    secret = generator.generate_key("authenticated encrypted cookie", 32)
    encryptor = ActiveSupport::MessageEncryptor.new(secret, cipher: "aes-256-gcm", serializer: JSON)
    payload = {
      "session_id" => SecureRandom.hex(16),
      "warden.user.user.key" => [[user.id], user.authenticatable_salt],
    }
    encryptor.encrypt_and_sign(payload, purpose: "cookie.#{cookie_name}")
  end

  it "accepts a session cookie built the current way (control)" do
    cookies[cookie_name] = session_cookie(OpenSSL::Digest::SHA256)
    get "/events"
    expect(response).to have_http_status(200)
  end

  it "redirects a pre-upgrade (SHA1) session cookie to the sign-in page" do
    cookies[cookie_name] = session_cookie(OpenSSL::Digest::SHA1)
    get "/events"
    expect(response).to have_http_status(302)
    expect(URI(response.location).path).to eq("/users/sign_in")
  end
end
