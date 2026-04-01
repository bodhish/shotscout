import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["counter", "progressBar", "content", "shotName", "instruction", "duration", "whyToggle", "whyText"]
  static values = { shots: Array, planId: Number, sessionPath: String }

  connect() {
    this.currentIndex = 0
    this.shotsDone = 0
    this.shotsSkipped = 0
    this.shotData = this.shotsValue.map(s => ({ position: s.position, status: "pending" }))

    // Cache plan in localStorage for offline support
    const cacheKey = `shotscout_shoot_${this.planIdValue}`
    localStorage.setItem(cacheKey, JSON.stringify({
      shots: this.shotsValue,
      currentIndex: 0,
      shotsDone: 0,
      shotsSkipped: 0,
      timestamp: Date.now()
    }))
  }

  done() {
    this.shotsDone++
    this.shotData[this.currentIndex].status = "done"
    this.advance()
  }

  skip() {
    this.shotsSkipped++
    this.shotData[this.currentIndex].status = "skipped"
    this.advance()
  }

  advance() {
    this.currentIndex++

    // Save progress to localStorage
    const cacheKey = `shotscout_shoot_${this.planIdValue}`
    localStorage.setItem(cacheKey, JSON.stringify({
      shots: this.shotsValue,
      currentIndex: this.currentIndex,
      shotsDone: this.shotsDone,
      shotsSkipped: this.shotsSkipped,
      timestamp: Date.now()
    }))

    if (this.currentIndex >= this.shotsValue.length) {
      this.complete()
      return
    }

    // Fade out
    this.contentTarget.style.opacity = "0"
    this.contentTarget.style.transform = "translateY(4px)"

    setTimeout(() => {
      this.updateUI()
      this.contentTarget.style.opacity = "1"
      this.contentTarget.style.transform = "translateY(0)"
    }, 150)
  }

  updateUI() {
    const shot = this.shotsValue[this.currentIndex]
    this.shotNameTarget.textContent = shot.name
    this.instructionTarget.textContent = shot.instruction
    this.durationTarget.textContent = shot.duration
    this.whyTextTarget.textContent = shot.purpose || ""
    this.whyTextTarget.classList.add("hidden")
    this.counterTarget.textContent = `Shot ${this.currentIndex + 1} of ${this.shotsValue.length}`
    this.progressBarTarget.style.width = `${((this.currentIndex + 1) / this.shotsValue.length * 100).toFixed(1)}%`
  }

  toggleWhy() {
    this.whyTextTarget.classList.toggle("hidden")
  }

  complete() {
    // Clear localStorage cache
    localStorage.removeItem(`shotscout_shoot_${this.planIdValue}`)

    // Submit completion via form
    const form = document.createElement("form")
    form.method = "POST"
    form.action = this.sessionPathValue

    const methodInput = document.createElement("input")
    methodInput.type = "hidden"
    methodInput.name = "_method"
    methodInput.value = "PATCH"
    form.appendChild(methodInput)

    const csrfToken = document.querySelector("meta[name='csrf-token']")?.content
    if (csrfToken) {
      const tokenInput = document.createElement("input")
      tokenInput.type = "hidden"
      tokenInput.name = "authenticity_token"
      tokenInput.value = csrfToken
      form.appendChild(tokenInput)
    }

    const fields = {
      complete: "true",
      shots_completed: this.shotsDone,
      shots_skipped: this.shotsSkipped,
      shot_data: JSON.stringify(this.shotData)
    }

    Object.entries(fields).forEach(([name, value]) => {
      const input = document.createElement("input")
      input.type = "hidden"
      input.name = name
      input.value = value
      form.appendChild(input)
    })

    document.body.appendChild(form)
    form.submit()
  }
}
