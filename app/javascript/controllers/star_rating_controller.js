import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["star", "input"]

  rate(event) {
    const value = parseInt(event.currentTarget.dataset.value)
    this.inputTarget.value = value

    this.starTargets.forEach((star, index) => {
      if (index < value) {
        star.classList.remove("text-stone-300")
        star.classList.add("text-terracotta")
      } else {
        star.classList.remove("text-terracotta")
        star.classList.add("text-stone-300")
      }
    })
  }
}
