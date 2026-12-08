import { Controller } from "@hotwired/stimulus"

// Filters recent dashboard orders instantly by status tab and search query.
export default class extends Controller {
  static targets = ["tab", "row", "search", "emptyState"]

  connect() {
    this.activeStatus = "all"
  }

  selectStatus(event) {
    this.activeStatus = event.currentTarget.dataset.status

    this.tabTargets.forEach((tab) => {
      tab.classList.toggle("is-active", tab.dataset.status === this.activeStatus)
    })

    this.applyFilters()
  }

  filter() {
    this.applyFilters()
  }

  applyFilters() {
    const query = this.hasSearchTarget
      ? this.searchTarget.value.trim().toLowerCase()
      : ""

    let visibleCount = 0

    this.rowTargets.forEach((row) => {
      const rowStatus = row.dataset.status
      const rowSearch = row.dataset.search || ""

      const matchesStatus =
        this.activeStatus === "all" || rowStatus === this.activeStatus
      const matchesQuery = query === "" || rowSearch.includes(query)

      const visible = matchesStatus && matchesQuery
      row.classList.toggle("is-hidden", !visible)

      if (visible) visibleCount += 1
    })

    if (this.hasEmptyStateTarget) {
      this.emptyStateTarget.classList.toggle("is-hidden", visibleCount > 0)
    }
  }
}
