// app/javascript/controllers/tabs_controller.js
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["tab", "content"]
  
  connect() {
    // Inicializar a primeira tab como ativa
    this.switchTab({ currentTarget: this.tabTargets[0] })
  }
  
  switchTab(event) {
    const selectedTab = event.currentTarget
    const tabName = selectedTab.dataset.tab
    
    // Atualizar as classes das tabs
    this.tabTargets.forEach(tab => {
      if (tab.dataset.tab === tabName) {
        tab.classList.add("bg-gradient-to-r", "from-emerald-500", "to-emerald-600", "text-white")
        tab.classList.remove("text-gray-700", "hover:bg-gray-50")
      } else {
        tab.classList.remove("bg-gradient-to-r", "from-emerald-500", "to-emerald-600", "text-white")
        tab.classList.add("text-gray-700", "hover:bg-gray-50")
      }
    })
    
    // Mostrar/esconder o conteúdo correspondente
    this.contentTargets.forEach(content => {
      if (content.dataset.tab === tabName) {
        content.classList.remove("hidden")
        content.classList.add("block")
      } else {
        content.classList.add("hidden")
        content.classList.remove("block")
      }
    })
  }
}