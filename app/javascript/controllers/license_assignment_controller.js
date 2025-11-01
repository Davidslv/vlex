import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static values = { errorMessage: String }

  handleAssignSubmit(event) {
    event.preventDefault()
    this.submitForm(event.currentTarget)
  }

  handleUnassignSubmit(event) {
    event.preventDefault()
    this.submitForm(event.currentTarget)
  }

  submitForm(form) {
    const productIds = Array.from(this.element.querySelectorAll('input[name="product_ids[]"]:checked')).map(cb => cb.value)
    const userIds = Array.from(this.element.querySelectorAll('input[name="user_ids[]"]:checked')).map(cb => cb.value)

    if (productIds.length === 0 || userIds.length === 0) {
      alert(this.errorMessageValue || 'Please select at least one product and one user.')
      return
    }

    form.querySelectorAll('input[type="hidden"][name="product_ids[]"], input[type="hidden"][name="user_ids[]"]').forEach(input => input.remove())

    productIds.forEach(id => {
      const input = document.createElement('input')
      input.type = 'hidden'
      input.name = 'product_ids[]'
      input.value = id
      form.appendChild(input)
    })

    userIds.forEach(id => {
      const input = document.createElement('input')
      input.type = 'hidden'
      input.name = 'user_ids[]'
      input.value = id
      form.appendChild(input)
    })

    form.submit()
  }
}
