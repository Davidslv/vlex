import { Controller } from "@hotwired/stimulus"

export default class extends Controller {

  console.log('📦 Hello Controller file loaded!');
  connect() {
    console.log('🚀 Hello Controller CONNECTED!')
    console.log('Controller element:', this.element)
    this.element.textContent = "Hello World!"
  }
}
