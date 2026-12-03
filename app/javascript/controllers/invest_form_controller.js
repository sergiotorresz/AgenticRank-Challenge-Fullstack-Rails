import { Controller } from "@hotwired/stimulus"

// Client-side UX guard for the invest form: disables the submit button while
// the request is in flight so a slow double-click doesn't feel broken. The
// authoritative duplicate-submission guard is the unique idempotency_key.
export default class extends Controller {
  static targets = ["amount", "submit"]

  connect() {
    this.onSubmitStart = this.disableSubmit.bind(this)
    this.onSubmitEnd = this.enableSubmit.bind(this)
    this.element.addEventListener("turbo:submit-start", this.onSubmitStart)
    this.element.addEventListener("turbo:submit-end", this.onSubmitEnd)
  }

  disconnect() {
    this.element.removeEventListener("turbo:submit-start", this.onSubmitStart)
    this.element.removeEventListener("turbo:submit-end", this.onSubmitEnd)
  }

  disableSubmit() {
    if (!this.hasSubmitTarget) return

    this.submitTarget.disabled = true
    this.submitTarget.value = "Investing..."
  }

  enableSubmit() {
    if (!this.hasSubmitTarget) return

    this.submitTarget.disabled = false
    this.submitTarget.value = "Invest"
  }
}
