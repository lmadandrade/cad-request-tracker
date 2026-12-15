# ApplicationController
# Version 1.1 - 15/12/2026 - Lucas Andrade
#
# parent of all my controllers, so the role helpers here work on every page
# there are no real logins, the role and name are just kept in the session

class ApplicationController < ActionController::Base
  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern

  # Changes to the importmap will invalidate the etag for HTML responses
  stale_when_importmap_changes

  ROLES = [ "reviewer", "requester" ]

  # so the views can use them too
  helper_method :current_role, :current_name, :reviewer?, :requester?

  # anyone who hasnt picked a role yet is a reviewer
  def current_role
    ROLES.include?(session[:role]) ? session[:role] : "reviewer"
  end

  # the name the requester typed in the role menu
  def current_name
    session[:name]
  end

  def reviewer?
    current_role == "reviewer"
  end

  def requester?
    current_role == "requester"
  end

  private

  # stops a requester doing reviewer stuff
  def reviewers_only
    redirect_to root_path, alert: "Only a reviewer can do that." unless reviewer?
  end
end
