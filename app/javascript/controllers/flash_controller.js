import { Controller } from "@hotwired/stimulus"

// Allows users to dismiss flash notice/alert banners.
export default class extends Controller {
  dismiss() {
    this.element.remove()
  }
}
