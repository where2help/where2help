class IcalFile < BaseService
  def initialize(item: nil, attendee: nil)
    @item = item
    @attendee = attendee
    if item.is_a?(Event)
      @title = item.title
      @desc = item.description
      @address = item.address
    elsif item.is_a?(Shift)
      @title = item.event.title
      @desc = item.event.description
      @address = item.event.address
    else
      raise ArgumentError, 'Invalid item type'
    end
  end

  def call
    cal.to_ical
  end

  private

  attr_reader :item, :attendee, :title, :desc, :address

  def cal
    calendar = Icalendar::Calendar.new
    calendar.event do |event|
      event.summary     = title
      event.description = desc
      event.dtstart     = utc(item.starts_at)
      event.dtend       = utc(item.ends_at)
      event.location    = address
      event.url         = polymorphic_url(item, host: host)
      event.append_attendee("mailto:#{attendee.email}") if attendee.try(:email).present?
      event.alarm do |alarm|
        alarm.action      = "DISPLAY"
        alarm.description = title
        alarm.trigger     = "-PT15M"
      end
    end
    calendar
  end

  def utc(time)
    Icalendar::Values::DateTime.new(time.utc, "tzid" => "UTC") if time
  end
end
