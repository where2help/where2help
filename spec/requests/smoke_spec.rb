require "rails_helper"

# Hits every public GET route once and checks it renders. Views and JS have no
# other coverage, so this is the gate that catches a page breaking during the
# framework upgrade.
RSpec.describe "Smoke: public GET routes", type: :request do
  let(:ngo) { create(:ngo, :confirmed) }
  let(:user) { create(:user) }
  let!(:event) { create(:event, :with_shift, :published, ngo: ngo) }
  let(:shift) { event.shifts.first }
  let!(:ongoing_event) { create(:ongoing_event, :published, ngo: ngo) }

  describe "signed out" do
    [
      "/",
      "/terms_and_conditions",
      "/barrier_free",
      "/privacy",
      "/how_to",
      "/robots.txt",
      "/users/sign_in",
      "/users/sign_up",
      "/users/password/new",
      "/users/confirmation/new",
      "/ngos/sign_in",
      "/ngos/sign_up",
      "/ngos/password/new",
      "/ngos/confirmation/new",
    ].each do |path|
      it "GET #{path} renders" do
        get path
        expect(response).to have_http_status(200)
      end
    end

    it "redirects volunteer pages to the volunteer sign-in" do
      get "/events"
      expect(response).to have_http_status(302)
      expect(URI(response.location).path).to eq("/users/sign_in")
    end

    it "redirects NGO pages to the NGO sign-in" do
      get "/ngos/events"
      expect(response).to have_http_status(302)
      expect(URI(response.location).path).to eq("/ngos/sign_in")
    end
  end

  describe "signed in as volunteer" do
    before { sign_in user, scope: :user }

    it "GET / renders the events index" do
      get "/"
      expect(response).to have_http_status(200)
    end

    it "GET /events renders" do
      get "/events"
      expect(response).to have_http_status(200)
    end

    it "GET /events/:id renders" do
      get "/events/#{event.id}"
      expect(response).to have_http_status(200)
    end

    it "GET /ongoing_events renders" do
      get "/ongoing_events"
      expect(response).to have_http_status(200)
    end

    it "GET /ongoing_events/:id renders" do
      get "/ongoing_events/#{ongoing_event.id}"
      expect(response).to have_http_status(200)
    end

    it "GET /shifts/:id renders" do
      get "/shifts/#{shift.id}"
      expect(response).to have_http_status(200)
    end

    it "GET /shifts/:id/cal.ics returns a calendar" do
      get "/shifts/#{shift.id}/cal.ics"
      expect(response).to have_http_status(200)
      expect(response.content_type).to start_with("text/calendar")
    end

    it "GET /schedule renders" do
      get "/schedule"
      expect(response).to have_http_status(200)
    end

    it "GET /users/edit renders" do
      get "/users/edit"
      expect(response).to have_http_status(200)
    end
  end

  describe "signed in as NGO" do
    before { sign_in ngo, scope: :ngo }

    it "GET / renders the NGO events index" do
      get "/"
      expect(response).to have_http_status(200)
    end

    [
      "/ngos/events",
      "/ngos/events/new",
      "/ngos/ongoing_events",
      "/ngos/ongoing_events/new",
      "/ngos/blocking",
      "/ngos/edit",
    ].each do |path|
      it "GET #{path} renders" do
        get path
        expect(response).to have_http_status(200)
      end
    end

    it "GET /ngos/events/:id renders" do
      get "/ngos/events/#{event.id}"
      expect(response).to have_http_status(200)
    end

    it "GET /ngos/events/:id/edit renders" do
      get "/ngos/events/#{event.id}/edit"
      expect(response).to have_http_status(200)
    end

    it "GET /ngos/events/:id/cal.ics returns a calendar" do
      get "/ngos/events/#{event.id}/cal.ics"
      expect(response).to have_http_status(200)
      expect(response.content_type).to start_with("text/calendar")
    end

    it "GET /ngos/ongoing_events/:id renders" do
      get "/ngos/ongoing_events/#{ongoing_event.id}"
      expect(response).to have_http_status(200)
    end

    it "GET /ngos/ongoing_events/:id/edit renders" do
      get "/ngos/ongoing_events/#{ongoing_event.id}/edit"
      expect(response).to have_http_status(200)
    end
  end
end
