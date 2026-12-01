require "rails_helper"

# Rails 7.0 switched the cookie key generator from SHA1 to SHA256, so session
# cookies issued before the upgrade can no longer be decrypted. The
# authentication spec requires that such a visitor is simply asked to sign in
# again, without an error.
RSpec.describe "Session cookie from before the upgrade", type: :request do
  let(:user) { create(:user) }
  let(:cookie_name) { "_where2help_session" }

  # A session cookie in the format the Rails 5.2-6.1 releases wrote:
  # AES-256-GCM, JSON serializer, purpose metadata, SHA1 key generator.
  # (Built the same way with SHA256 it authenticated on Rails 7.0, which
  # shows the format is right and only the key derivation differs.)
  def pre_upgrade_session_cookie
    generator = ActiveSupport::KeyGenerator.new(Rails.application.secret_key_base, iterations: 1000, hash_digest_class: OpenSSL::Digest::SHA1)
    secret = generator.generate_key("authenticated encrypted cookie", 32)
    encryptor = ActiveSupport::MessageEncryptor.new(secret, cipher: "aes-256-gcm", serializer: JSON)
    payload = {
      "session_id" => SecureRandom.hex(16),
      "warden.user.user.key" => [[user.id], user.authenticatable_salt],
    }
    encryptor.encrypt_and_sign(payload, purpose: "cookie.#{cookie_name}")
  end

  it "serves the page to a volunteer with a current session (control)" do
    sign_in user, scope: :user
    get "/events"
    expect(response).to have_http_status(200)
  end

  it "redirects a pre-upgrade session cookie to the sign-in page without error" do
    cookies[cookie_name] = pre_upgrade_session_cookie
    get "/events"
    expect(response).to have_http_status(302)
    expect(URI(response.location).path).to eq("/users/sign_in")
  end
end
