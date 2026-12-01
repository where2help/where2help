require "rails_helper"

RSpec.describe "No third-party sign-in", type: :request do
  ["/users/auth/github/callback", "/ngos/auth/github/callback", "/users/auth/x/callback", "/ngos/auth/x/callback"].each do |path|
    it "GET #{path} responds 404" do
      expect(status_for(:get, path)).to eq(404)
    end

    it "POST #{path} responds 404" do
      expect(status_for(:post, path)).to eq(404)
    end
  end
end
