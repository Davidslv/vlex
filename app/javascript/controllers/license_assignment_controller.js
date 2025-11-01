import { Controller } from "@hotwired/stimulus"

// Connects to data-controller="license-assignment"
export default class extends Controller {
  static targets = ["assignForm", "unassignForm", "productCheckbox", "userCheckbox"]
  static values = { errorMessage: String }

  connect() {
    try {
      // Clean up any leftover hidden inputs from previous submissions on page load
      this.cleanupHiddenInputs()

      // Set up event listeners for checkbox changes
      this.setupCheckboxListeners()
    } catch (error) {
      console.error('Error in license assignment controller connect():', error)
    }
  }

  setupCheckboxListeners() {
    // Find all product and user checkboxes
    const productCheckboxes = this.element.querySelectorAll('input[type="checkbox"][name="product_ids[]"]')
    const userCheckboxes = this.element.querySelectorAll('input[type="checkbox"][name="user_ids[]"]')

    // Add change listeners to product checkboxes
    productCheckboxes.forEach((checkbox) => {
      checkbox.addEventListener('change', () => {
        this.logCurrentSelection()
      })
    })

    // Add change listeners to user checkboxes
    userCheckboxes.forEach((checkbox) => {
      checkbox.addEventListener('change', () => {
        this.logCurrentSelection()
      })
    })
  }

  logCurrentSelection() {
    // This method can be used for debugging if needed
    // Currently kept for potential future use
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
    // Always remove any existing hidden inputs first
    form.querySelectorAll('input[type="hidden"][name="product_ids[]"], input[type="hidden"][name="user_ids[]"]').forEach(input => {
      input.remove()
    })

    // Add checked values as hidden inputs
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

    // Find checked checkboxes using the name attribute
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

    // event.currentTarget is the form element (since the action is on the form)
    const form = event.currentTarget
    this.addFormData(form, productCheckboxes, userCheckboxes)

    // Submit the form programmatically after adding hidden inputs
    form.submit()
  }

  handleUnassignSubmit(event) {
    event.preventDefault()
    this.cleanupHiddenInputs()

    // Find checked checkboxes using the name attribute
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

    // event.currentTarget is the form element (since the action is on the form)
    const form = event.currentTarget
    this.addFormData(form, productCheckboxes, userCheckboxes)

    // Submit the form programmatically after adding hidden inputs
    form.submit()
  }
}

