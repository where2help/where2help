require "rails_helper"

RSpec.describe Devise::Mailer, type: :mailer do
  it "renders confirmation instructions in the app mailer layout with inlined CSS" do
    user = create(:user, confirmed_at: nil)
    Devise::Mailer.confirmation_instructions(user, "token123").deliver_now
    mail = ActionMailer::Base.deliveries.last
    html = mail.html_part.body.to_s

    expect(html).to include("confirmation_token=token123")
    expect(html).to include("email_header") # header image from layouts/mailer
    expect(html).to match(/style="[^"]+"/)
    expect(mail.text_part.body.to_s).to include("confirmation_token=token123")
  end
end
