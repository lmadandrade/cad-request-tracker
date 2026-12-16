# TicketErrorMessagesTest
# Version 1.0 - 16/12/2026 - Lucas Andrade
#
# the red error box on the ticket form should use plain words
# a dropdown left empty should say it must be chosen, not "is not included in the list"

require "test_helper"

class TicketErrorMessagesTest < ActionDispatch::IntegrationTest
  test "empty dropdowns say they must be chosen" do
    post tickets_path, params: { ticket: { title: "Printer jam", description: "Paper stuck again", ticket_type: "", department: "", category: "Hardware", severity: "" } }

    assert_response :unprocessable_content
    assert_select ".alert-danger li", "Ticket type must be chosen"
    assert_select ".alert-danger li", "Department must be chosen"
    assert_select ".alert-danger li", "Severity must be chosen"
  end
end
