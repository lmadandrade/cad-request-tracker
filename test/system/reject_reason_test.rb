# RejectReasonTest
# Version 1.0 - 16/12/2026 - Lucas Andrade
#
# browser test for the reject reason box on the ticket page
# the box is shown by my stimulus controller, so only a real browser can test it
# ticket two in the sample data is In progress and claimed

require "application_system_test_case"

class RejectReasonTest < ApplicationSystemTestCase
  test "the reason box only shows when Rejected is picked and the reason is sent" do
    visit ticket_path(tickets(:two))

    # the reason box starts hidden
    assert_no_selector "textarea#reason"

    # picking Rejected shows it and changes the button text
    select "Rejected", from: "status"
    assert_selector "textarea#reason"
    assert_button "Reject and send"

    # reject with a reason, it ends up on the ticket and in the conversation
    fill_in "reason", with: "Needs manager approval"
    click_button "Reject and send"

    assert_text "Ticket status updated."
    assert_text "Needs manager approval"
  end
end
