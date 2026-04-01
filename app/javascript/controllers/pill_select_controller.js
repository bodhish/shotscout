import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["group", "multiGroup", "input"]

  select(event) {
    const btn = event.currentTarget
    const group = btn.closest("[data-pill-select-target='group']")
    const fieldName = group.dataset.field

    // Deselect all in this group
    group.querySelectorAll(".pill-btn").forEach(b => delete b.dataset.selected)
    // Select this one
    btn.dataset.selected = ""

    // Update the hidden input
    const input = this.element.querySelector(`input[name='${fieldName}']`)
    if (input) input.value = btn.dataset.value

    // Remove old hidden inputs for this field if they exist
    this.element.querySelectorAll(`input[type='hidden'][name='${fieldName}'][data-generated]`).forEach(i => i.remove())
  }

  toggleMulti(event) {
    const btn = event.currentTarget
    const group = btn.closest("[data-pill-select-target='multiGroup']")
    const fieldName = group.dataset.field

    // Toggle selection
    if (btn.dataset.selected !== undefined) {
      delete btn.dataset.selected
    } else {
      btn.dataset.selected = ""
    }

    // Remove old generated hidden inputs
    this.element.querySelectorAll(`input[type='hidden'][name='${fieldName}'][data-generated]`).forEach(i => i.remove())

    // Create hidden inputs for each selected value
    group.querySelectorAll(".pill-btn[data-selected]").forEach(selectedBtn => {
      const input = document.createElement("input")
      input.type = "hidden"
      input.name = fieldName
      input.value = selectedBtn.dataset.value
      input.dataset.generated = ""
      this.element.appendChild(input)
    })
  }
}
