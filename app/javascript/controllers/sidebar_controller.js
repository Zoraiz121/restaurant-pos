import { Controller } from "@hotwired/stimulus"

// Controls the responsive mobile sidebar drawer open/close state.
export default class extends Controller {
  static targets = ["sidebar", "backdrop"]

  toggle() {
    this.sidebarTarget.classList.toggle("is-open")
    this.backdropTarget.classList.toggle("is-open")
  }

  close() {
    this.sidebarTarget.classList.remove("is-open")
    this.backdropTarget.classList.remove("is-open")
  }
}
