import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["assignForm", "unassignForm"]
  static values = { errorMessage: String }

  connect() {
    this.cleanupHiddenInputs()
  }

  cleanupHiddenInputs() {
    if (this.hasAssignFormTarget) {
      this.assignFormTargets.forEach(form => {
        form.querySelectorAll('input[type="hidden"][name="product_ids[]"], input[type="hidden"][name="user_ids[]"]').forEach(input => {
          input.remove()
        })
      })
    }

    if (this.hasUnassignFormTarget) {
      this.unassignFormTargets.forEach(form => {
        form.querySelectorAll('input[type="hidden"][name="product_ids[]"], input[type="hidden"][name="user_ids[]"]').forEach(input => {
          input.remove()
        })
      })
    }
  }

  addFormData(form, productCheckboxes, userCheckboxes) {
    form.querySelectorAll('input[type="hidden"][name="product_ids[]"], input[type="hidden"][name="user_ids[]"]').forEach(input => {
      input.remove()
    })

    productCheckboxes.forEach(checkbox => {
      const input = document.createElement('input')
      input.type = 'hidden'
      input.name = 'product_ids[]'
      input.value = checkbox.value
      form.appendChild(input)
    })

    userCheckboxes.forEach(checkbox => {
      const input = document.createElement('input')
      input.type = 'hidden'
      input.name = 'user_ids[]'
      input.value = checkbox.value
      form.appendChild(input)
    })
  }

  handleAssignSubmit(event) {
    event.preventDefault()
    this.cleanupHiddenInputs()

    const productCheckboxes = Array.from(
      this.element.querySelectorAll('input[type="checkbox"][name="product_ids[]"]')
    ).filter(cb => cb.checked)

    const userCheckboxes = Array.from(
      this.element.querySelectorAll('input[type="checkbox"][name="user_ids[]"]')
    ).filter(cb => cb.checked)

    if (productCheckboxes.length === 0 || userCheckboxes.length === 0) {
      alert(this.errorMessageValue || 'Please select at least one product and one user.')
      return false
    }

    const form = event.currentTarget
    this.addFormData(form, productCheckboxes, userCheckboxes)
    form.submit()
  }

  handleUnassignSubmit(event) {
    event.preventDefault()
    this.cleanupHiddenInputs()

    const productCheckboxes = Array.from(
      this.element.querySelectorAll('input[type="checkbox"][name="product_ids[]"]')
    ).filter(cb => cb.checked)

    const userCheckboxes = Array.from(
      this.element.querySelectorAll('input[type="checkbox"][name="user_ids[]"]')
    ).filter(cb => cb.checked)

    if (productCheckboxes.length === 0 || userCheckboxes.length === 0) {
      alert(this.errorMessageValue || 'Please select at least one product and one user.')
      return false
    }

    const form = event.currentTarget
    this.addFormData(form, productCheckboxes, userCheckboxes)
    form.submit()
  }
}

