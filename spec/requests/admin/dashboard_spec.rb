require "rails_helper"

RSpec.describe "Admin dashboard", type: :request do
  let(:admin) { create(:user, admin: true) }

  it "redirects a signed-out visitor away from the admin area" do
    get "/admin"
    expect(response).to have_http_status(302)
    expect(URI(response.location).path).to eq("/")
  end

  it "redirects a non-admin volunteer away from the admin area" do
    sign_in create(:user), scope: :user
    get "/admin"
    expect(response).to have_http_status(302)
    expect(URI(response.location).path).to eq("/")
  end

  context "as admin" do
    before { sign_in admin, scope: :user }

    it "renders the dashboard with cumulative statistics" do
      create(:event, :with_shift, :published)
      get "/admin"
      expect(response).to have_http_status(200)
      expect(response.body).to include("Statistik gesamt bisher")
    end

    it "returns date-filtered statistics as JSON" do
      shift = create(:event, :with_shift, :published).shifts.first
      from = (shift.starts_at - 1.day).to_date.iso8601
      to = (shift.starts_at + 1.day).to_date.iso8601

      post "/admin/dashboard/date_filtered", params: { from_date: from, to_date: to }

      expect(response).to have_http_status(200)
      fields = JSON.parse(response.body).fetch("update_fields")
      expect(fields["shift_count"]).to eq(1)
      expect(fields).to include("user_count", "ngo_count", "hours_needed", "report_created_at")
    end
  end
end
