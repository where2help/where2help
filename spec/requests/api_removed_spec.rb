require "rails_helper"

RSpec.describe "Removed token API", type: :request do
  ["/api/v1/events", "/api/v1/events/1", "/api/v1/languages", "/api/v1/abilities"].each do |path|
    it "GET #{path} responds 404 without a TOKEN header" do
      status = status_for(:get, path, headers: { "Authorization" => "Token token=anything" })
      expect(status).to eq(404)
      expect(response&.headers.to_h).not_to have_key("TOKEN")
    end
  end

  ["/api/v1/users/login", "/api/v1/users/register", "/api/v1/shifts/opt_in"].each do |path|
    it "POST #{path} responds 404" do
      expect(status_for(:post, path, params: { email: "a@b.c", password: "x" })).to eq(404)
    end
  end
end
