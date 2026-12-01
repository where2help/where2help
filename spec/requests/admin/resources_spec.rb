require "rails_helper"

RSpec.describe "Admin resources", type: :request do
  let(:admin) { create(:user, admin: true) }
  before { sign_in admin, scope: :user }

  {
    "users" => -> { create(:user) },
    "ngos" => -> { create(:ngo, :confirmed) },
    "events" => -> { create(:event, :with_shift) },
    "ongoing_events" => -> { create(:ongoing_event) },
    "ongoing_event_categories" => -> { create(:ongoing_event_category) },
    "abilities" => -> { create(:ability) },
    "languages" => -> { create(:language) },
  }.each do |resource, factory|
    describe resource do
      let!(:record) { instance_exec(&factory) }

      it "renders the index" do
        get "/admin/#{resource}"
        expect(response).to have_http_status(200)
      end

      it "renders the show page" do
        get "/admin/#{resource}/#{record.id}"
        expect(response).to have_http_status(200)
      end
    end
  end

  describe "soft-deleted records" do
    it "lists only deleted users in the deleted scope" do
      kept = create(:user, last_name: "Keptperson")
      gone = create(:user, last_name: "Goneperson")
      gone.destroy

      get "/admin/users", params: { scope: "only_deleted" }

      expect(response).to have_http_status(200)
      expect(response.body).to include("Goneperson")
      expect(response.body).not_to include("Keptperson")
    end

    it "shows a soft-deleted event" do
      event = create(:event, :with_shift)
      event.destroy
      expect(event.reload.deleted_at).to be_present

      get "/admin/events/#{event.id}"

      expect(response).to have_http_status(200)
    end
  end

  it "updates an NGO from the edit form and redirects to its show page" do
    ngo = create(:ngo, :confirmed)
    get "/admin/ngos/#{ngo.id}/edit"
    expect(response).to have_http_status(200)

    patch "/admin/ngos/#{ngo.id}", params: { ngo: { name: "Renamed NGO" } }

    expect(URI(response.location).path).to eq("/admin/ngos/#{ngo.id}")
    expect(ngo.reload.name).to eq("Renamed NGO")
  end
end
