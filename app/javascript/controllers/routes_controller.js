// app/javascript/controllers/routes_controller.js
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["searchInput", "statusFilter", "tableBody", "newRouteModal", "mapModal"]
  
  connect() {
    // Inicialização
  }
  
  search() {
    const searchTerm = this.searchInputTarget.value.toLowerCase()
    const statusFilter = this.statusFilterTarget.value
    
    this.filterRoutes(searchTerm, statusFilter)
  }
  
  filter() {
    const searchTerm = this.searchInputTarget.value.toLowerCase()
    const statusFilter = this.statusFilterTarget.value
    
    this.filterRoutes(searchTerm, statusFilter)
  }
  
  filterRoutes(searchTerm, statusFilter) {
    // Filtrar as rotas na tabela
    const rows = this.tableBodyTarget.querySelectorAll("tr")
    
    rows.forEach(row => {
      const name = row.cells[0].textContent.toLowerCase()
      const region = row.cells[1].textContent.toLowerCase()
      const status = row.dataset.status
      
      const matchesSearch = name.includes(searchTerm) || region.includes(searchTerm)
      const matchesStatus = statusFilter === "all" || status === statusFilter
      
      row.classList.toggle("hidden", !(matchesSearch && matchesStatus))
    })
    
    // Filtrar os cards
    const cards = document.querySelectorAll("[data-tabs-target='content'][data-tab='cards'] > div > div")
    
    cards.forEach(card => {
      const cardName = card.querySelector("h3").textContent.toLowerCase()
      const cardRegion = card.querySelector(".flex.items-center.mt-1").textContent.toLowerCase()
      const cardStatus = card.dataset.status
      
      const matchesSearch = cardName.includes(searchTerm) || cardRegion.includes(searchTerm)
      const matchesStatus = statusFilter === "all" || cardStatus === statusFilter
      
      card.classList.toggle("hidden", !(matchesSearch && matchesStatus))
    })
  }
  
  openNewRouteModal() {
    this.newRouteModalTarget.classList.remove("hidden")
  }
  
  closeNewRouteModal() {
    this.newRouteModalTarget.classList.add("hidden")
  }
  
  showMap(event) {
    const routeId = event.currentTarget.dataset.routeId
    
    // Em um aplicativo real, você buscaria os detalhes da rota via AJAX
    // Para este exemplo, vamos apenas mostrar o modal
    this.mapModalTarget.classList.remove("hidden")
  }
  
  closeMapModal() {
    this.mapModalTarget.classList.add("hidden")
  }
  
  changeStatus(event) {
    const routeId = event.currentTarget.dataset.routeId
    const newStatus = event.currentTarget.dataset.status
    
    // Em um aplicativo real, você enviaria uma solicitação AJAX para atualizar o status
    // Para este exemplo, vamos apenas atualizar a interface
    
    // Encontrar a linha da tabela ou o card correspondente
    const row = event.currentTarget.closest("tr")
    if (row) {
      row.dataset.status = newStatus
      
      // Atualizar o badge de status
      const statusCell = row.cells[3]
      const statusBadge = statusCell.querySelector("span")
      
      if (newStatus === "active") {
        statusBadge.textContent = "Ativa"
        statusBadge.className = "px-2 inline-flex text-xs leading-5 font-semibold rounded-full bg-green-100 text-green-700"
      } else {
        statusBadge.textContent = "Inativa"
        statusBadge.className = "px-2 inline-flex text-xs leading-5 font-semibold rounded-full bg-gray-100 text-gray-700"
      }
      
      // Atualizar o botão de ação
      const actionButton = event.currentTarget
      if (newStatus === "active") {
        actionButton.textContent = "Desativar"
        actionButton.dataset.status = "inactive"
        actionButton.className = "w-full text-left px-4 py-2 text-sm text-red-600 hover:bg-red-50"
      } else {
        actionButton.textContent = "Ativar"
        actionButton.dataset.status = "active"
        actionButton.className = "w-full text-left px-4 py-2 text-sm text-green-600 hover:bg-green-50"
      }
      
      // Fechar o dropdown
      const dropdownMenu = event.currentTarget.closest("[data-dropdown-target='menu']")
      dropdownMenu.classList.add("hidden")
    }
    
    // Se for um card, atualizar o card também
    const cards = document.querySelectorAll(`[data-tabs-target='content'][data-tab='cards'] > div > div`)
    cards.forEach(card => {
      const cardButtons = card.querySelectorAll(`button[data-route-id='${routeId}']`)
      if (cardButtons.length > 0) {
        card.dataset.status = newStatus
        
        // Atualizar o badge de status
        const statusBadge = card.querySelector("span.inline-flex")
        
        // Atualizar o cabeçalho do card
        const cardHeader = card.querySelector("div.p-4")
        
        if (newStatus === "active") {
          statusBadge.textContent = "Ativa"
          statusBadge.className = "inline-flex items-center px-2.5 py-0.5 rounded-full text-xs font-medium mb-2 bg-green-100 text-green-700"
          cardHeader.className = "p-4 bg-gradient-to-r from-emerald-50 to-emerald-100"
        } else {
          statusBadge.textContent = "Inativa"
          statusBadge.className = "inline-flex items-center px-2.5 py-0.5 rounded-full text-xs font-medium mb-2 bg-gray-100 text-gray-700"
          cardHeader.className = "p-4 bg-gradient-to-r from-gray-50 to-gray-100"
        }
        
        // Atualizar o botão de ação
        cardButtons.forEach(button => {
          if (button.dataset.action === "routes#changeStatus") {
            if (newStatus === "active") {
              button.textContent = "Desativar"
              button.dataset.status = "inactive"
              button.className = "w-full text-left px-4 py-2 text-sm text-red-600 hover:bg-red-50"
            } else {
              button.textContent = "Ativar"
              button.dataset.status = "active"
              button.className = "w-full text-left px-4 py-2 text-sm text-green-600 hover:bg-green-50"
            }
          }
        })
      }
    })
  }
}