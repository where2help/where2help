require 'rails_helper'

RSpec.describe IcalFile do
  describe 'attributes' do
    context 'when initialized with event' do
      let(:event) { build :event, :with_shift }
      let(:ngo) { build :ngo }

      subject { described_class.new item: event, attendee: ngo }

      it 'has private attribute attendee' do
        expect(subject.send(:attendee)).to eq ngo
      end
      it 'has private attribute item' do
        expect(subject.send(:item)).to eq event
      end
      it 'has private attribute title' do
        expect(subject.send(:title)).to eq event.title
      end
      it 'has private attribute desc' do
        expect(subject.send(:desc)).to eq event.description
      end
      it 'has private attribute address' do
        expect(subject.send(:address)).to eq event.address
      end
    end
    context 'when initialized with shift' do
      let(:event) { build :event }
      let(:shift) { build :shift, event: event }
      let(:user) { build :user }

      subject { described_class.new item: shift, attendee: user }

      it 'has private attribute attendee' do
        expect(subject.send(:attendee)).to eq user
      end
      it 'has private attribute item' do
        expect(subject.send(:item)).to eq shift
      end
      it 'has private attribute title from event' do
        expect(subject.send(:title)).to eq event.title
      end
      it 'has private attribute desc from event' do
        expect(subject.send(:desc)).to eq event.description
      end
      it 'has private attribute address from event' do
        expect(subject.send(:address)).to eq event.address
      end
    end
    context 'when initialized with other item' do
      it 'raises an exception' do
        expect do
          described_class.new item: []
        end.to raise_error ArgumentError
      end
    end
  end

  describe '#call' do
    let(:ngo) { create :ngo }
    let(:event) { create :event, :with_shift, ngo: ngo, title: "Kochen", description: "Suppe", address: "Neubaugasse 1, 1070 Wien" }
    let(:shift) { event.shifts.first }
    let(:user) { create :user }

    def parse(ics)
      calendars = Icalendar::Calendar.parse(ics)
      expect(calendars.size).to eq 1
      expect(calendars.first.events.size).to eq 1
      calendars.first.events.first
    end

    it 'returns an ical string' do
      expect(described_class.new(item: event).call).to be_a String
    end

    it 'exports a shift with event fields, shift times, attendee and alarm' do
      vevent = parse(described_class.call(item: shift, attendee: user))

      expect(vevent.summary).to eq "Kochen"
      expect(vevent.description).to eq "Suppe"
      expect(vevent.location).to eq "Neubaugasse 1, 1070 Wien"
      expect(vevent.dtstart.to_i).to eq shift.starts_at.to_i
      expect(vevent.dtend.to_i).to eq shift.ends_at.to_i
      expect(vevent.url.to_s).to match %r{/shifts/#{shift.id}\z}
      expect(vevent.attendee.map(&:to_s)).to eq ["mailto:#{user.email}"]
      expect(vevent.alarms.size).to eq 1
      expect(vevent.alarms.first.action).to eq "DISPLAY"
      expect(vevent.alarms.first.description).to eq "Kochen"
    end

    it 'exports an event with its own start and end time' do
      create :shift, event: event, starts_at: shift.starts_at + 1.day, ends_at: shift.ends_at + 1.day
      event.reload
      vevent = parse(described_class.call(item: event, attendee: ngo))

      expect(vevent.dtstart.to_i).to eq event.starts_at.to_i
      expect(vevent.dtend.to_i).to eq event.ends_at.to_i
      expect(vevent.url.to_s).to match %r{/events/#{event.id}\z}
      expect(vevent.attendee.map(&:to_s)).to eq ["mailto:#{ngo.email}"]
      expect(vevent.alarms.size).to eq 1
    end

    it 'omits the attendee when none is given' do
      expect(parse(described_class.call(item: event)).attendee).to be_empty
    end
  end

  describe '.call' do
    let(:event) { create :event, :with_shift }
    subject { described_class.call item: event }

    it 'initializes new IcalFile and calls it' do
      expect(subject).to be_a String
    end
  end
end
