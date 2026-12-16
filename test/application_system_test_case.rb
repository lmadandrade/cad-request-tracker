# ApplicationSystemTestCase
# Version 1.1 - 16/12/2026 - Lucas Andrade
#
# base class for the browser tests, they open a real headless Chrome
# (no window) and click through the pages like a user would

require "test_helper"

# workaround: newer Chrome (158 and up) refuses the "*" origin that capybara 3.40.0
# sends when it resets the browser after each test, so the test passed but the cleanup crashed
# this swaps that one call for clearing the cookies and the local storage of my test server
# found in capybara issue 2865, I can delete this once capybara has a fix
module ChromeResetWithoutWildcard
  def execute_cdp(cmd, params = {})
    return super unless cmd == "Storage.clearDataForOrigin" && params[:origin] == "*"

    super("Network.clearBrowserCookies")
    if Array(params[:storageTypes]).include?("local_storage")
      super("Storage.clearDataForOrigin",
            origin: Capybara.current_session.server.base_url,
            storageTypes: "local_storage")
    end
  end
end

Capybara::Selenium::Driver::ChromeDriver.prepend(ChromeResetWithoutWildcard)

class ApplicationSystemTestCase < ActionDispatch::SystemTestCase
  # headless chrome so no window pops up, big screen so nothing is hidden in the mobile menu
  driven_by :selenium, using: :headless_chrome, screen_size: [ 1400, 1400 ]
end
