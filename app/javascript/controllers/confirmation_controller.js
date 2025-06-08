import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["form"]
  static values = {
    message: String,
    title: String,
    url: String,
  }

  connect() {
    console.log("Confirmation controller connected")
  }

  confirm(event) {
    event.preventDefault()

    const message = this.messageValue || "Tem certeza que deseja continuar?"
    const title = this.titleValue || "Confirmação"

    if (window.confirm(`${title}\n\n${message}`)) {
      if (this.hasFormTarget) {
        this.formTarget.submit()
      } else if (this.urlValue) {
        window.location.href = this.urlValue
      }
    }
  }

  delete(event) {
    event.preventDefault()

    const url = event.currentTarget.getAttribute("href") || this.urlValue
    const message = this.messageValue || "Tem certeza que deseja excluir este item? Esta ação não pode ser desfeita."
    const title = this.titleValue || "Excluir item"

    if (window.openDeleteModal) {
      window.openDeleteModal(url, title, message)
    } else {
      // Fallback if openDeleteModal is not available
      if (window.confirm(`${title}\n\n${message}`)) {
        const form = document.createElement("form")
        form.method = "POST"
        form.action = url
        form.style.display = "none"

        const csrfToken = document.querySelector('meta[name="csrf-token"]')
        if (csrfToken) {
          const csrfInput = document.createElement("input")
          csrfInput.type = "hidden"
          csrfInput.name = "authenticity_token"
          csrfInput.value = csrfToken.getAttribute("content")
          form.appendChild(csrfInput)
        }

        const methodInput = document.createElement("input")
        methodInput.type = "hidden"
        methodInput.name = "_method"
        methodInput.value = "DELETE"
        form.appendChild(methodInput)

        document.body.appendChild(form)
        form.submit()
      }
    }
  }
}
