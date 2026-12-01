require "rails_helper"

RSpec.describe "Calendar export", type: :request do
  let(:ngo) { create(:ngo, :confirmed) }
  let(:event) { create(:event, :with_shift, :published, ngo: ngo, title: "Kochen", description: "Suppe", address: "Neubaugasse 1") }
  let(:shift) { event.shifts.first }

  def vevent_from(response)
    expect(response).to have_http_status(200)
    expect(response.media_type).to eq "text/calendar"
    calendars = Icalendar::Calendar.parse(response.body)
    expect(calendars.size).to eq 1
    expect(calendars.first.events.size).to eq 1
    calendars.first.events.first
  end

  it "GET /shifts/:id/cal.ics returns the shift for the signed-in volunteer" do
    user = create(:user)
    sign_in user, scope: :user

    get "/shifts/#{shift.id}/cal.ics"
    vevent = vevent_from(response)

    expect(vevent.summary).to eq "Kochen"
    expect(vevent.description).to eq "Suppe"
    expect(vevent.location).to eq "Neubaugasse 1"
    expect(vevent.dtstart.to_i).to eq shift.starts_at.to_i
    expect(vevent.dtend.to_i).to eq shift.ends_at.to_i
    expect(vevent.url.to_s).to match %r{/shifts/#{shift.id}\z}
    expect(vevent.attendee.map(&:to_s)).to eq ["mailto:#{user.email}"]
    expect(vevent.alarms.size).to eq 1
  end

  it "GET /ngos/events/:id/cal.ics returns the event for the owning NGO" do
    sign_in ngo, scope: :ngo

    get "/ngos/events/#{event.id}/cal.ics"
    vevent = vevent_from(response)

    expect(vevent.summary).to eq "Kochen"
    expect(vevent.description).to eq "Suppe"
    expect(vevent.location).to eq "Neubaugasse 1"
    expect(vevent.dtstart.to_i).to eq event.starts_at.to_i
    expect(vevent.dtend.to_i).to eq event.ends_at.to_i
    expect(vevent.url.to_s).to match %r{/events/#{event.id}\z}
    expect(vevent.attendee.map(&:to_s)).to eq ["mailto:#{ngo.email}"]
    expect(vevent.alarms.size).to eq 1
  end

  it "rejects ongoing events" do
    expect { IcalFile.new(item: create(:ongoing_event)) }.to raise_error(ArgumentError)
  end
end
