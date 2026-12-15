# RolesController
# Version 1.0 - 15/12/2026 - Lucas Andrade
#
# saves the role picked in the navbar menu (reviewer or requester) in the session
# there are no real logins, so this is just a way to show the two views of the app

class RolesController < ApplicationController
  def update
    role = params[:role]
    name = params[:name].to_s.strip

    # only the two known roles are accepted
    unless ROLES.include?(role)
      redirect_to root_path, alert: "That role doesnt exist."
      return
    end

    # a requester has to give a name, its saved on the tickets they submit
    if role == "requester" && name.blank?
      redirect_back fallback_location: root_path, alert: "Type your name to switch to requester."
      return
    end

    session[:role] = role
    # requester needs a name, a reviewer can add one for claiming
    session[:name] = name.first(50).presence

    redirect_to root_path, notice: "You are now using the app as #{role}."
  end
end
