// RejectReasonController
// Version 1.0 - 14/12/2026 - Lucas Andrade
//
// shows the reason box only when Rejected is picked in the status dropdown

import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = [ "select", "box", "text", "button" ]
  static values = { current: String }

  connect() {
    this.toggle()
  }

  toggle() {
    const rejecting = this.selectTarget.value === "Rejected" && this.currentValue !== "Rejected"

    this.boxTarget.classList.toggle("d-none", !rejecting)
    this.textTarget.required = rejecting
    this.buttonTarget.value = rejecting ? "Reject and send" : "Update status"
  }
}