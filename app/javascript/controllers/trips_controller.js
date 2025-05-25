// app/javascript/controllers/trips_controller.js
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["searchInput", "statusFilter", "tableBody", "newTripModal", "detailsModal"]
  
  connect() {
    // Inicialização
  }
  
  search() {
    const searchTerm = this.searchInputTarget.value.toLowerCase()
    const statusFilter = this.statusFilterTarget.value
    
    this.filterTrips(searchTerm, statusFilter)
  }
  
  filter() {
    const searchTerm = this.searchInputTarget.value.toLowerCase()
    const statusFilter = this.statusFilterTarget.value
    
    this.filterTrips(searchTerm, statusFilter)
  }
  
  filterTrips(searchTerm, statusFilter) {
    // Filtrar as viagens na tabela
    const rows = this.tableBodyTarget.querySelectorAll("tr")
    
    rows.forEach(row => {
      const route = row.cells[0].textContent.toLowerCase()
      const employee = row.cells[1].textContent.toLowerCase()
      const vehicle = row.cells[2].textContent.toLowerCase()
      const status = row.dataset.status
      
      const matchesSearch = route.includes(searchTerm) || 
                           employee.includes(searchTerm) || 
                           vehicle.includes(searchTerm)
      const matchesStatus = statusFilter === "all" || status === statusFilter
      
      row.classList.toggle("hidden", !(matchesSearch && matchesStatus))
    })
    
    // Filtrar os cards
    const cards = document.querySelectorAll("[data-tabs-target='content'][data-tab='cards'] > div > div")
    
    cards.forEach(card => {
      const cardRoute = card.querySelector("h3").textContent.toLowerCase()
      const cardEmployee = card.querySelector(".flex.items-center span.font-medium").textContent.toLowerCase()
      const cardVehicle = card.querySelector(".flex.items-center:nth-child(2) span").textContent.toLowerCase()
      const cardStatus = card.dataset.status
      
      const matchesSearch = cardRoute.includes(searchTerm) || 
                           cardEmployee.includes(searchTerm) || 
                           cardVehicle.includes(searchTerm)
      const matchesStatus = statusFilter === "all" || cardStatus === statusFilter
      
      card.classList.toggle("hidden", !(matchesSearch && matchesStatus))
    })
  }
  
  openNewTripModal() {
    this.newTripModalTarget.classList.remove("hidden")
  }
  
  closeNewTripModal() {
    this.newTripModalTarget.classList.add("hidden")
  }
  
  showDetails(event) {
    const tripId = event.currentTarget.dataset.tripId
    
    // Em um aplicativo real, você buscaria os detalhes da viagem via AJAX
    // Para este exemplo, vamos apenas mostrar o modal
    this.detailsModalTarget.classList.remove("hidden")
  }
  
  closeDetailsModal() {
    this.detailsModalTarget.classList.add("hidden")
  }
  
  finishTrip(event) {
    const tripId = event.currentTarget.dataset.tripId
    
    // Em um aplicativo real, você enviaria uma solicitação AJAX para finalizar a viagem
    // Para este exemplo, vamos apenas atualizar a interface
    
    // Encontrar a linha da tabela ou o card correspondente
    const row = event.currentTarget.closest("tr")
    if (row) {
      row.dataset.status = "completed"
      
      // Atualizar o badge de status
      const statusCell = row.cells[7]
      const statusBadge = statusCell.querySelector("span")
      statusBadge.textContent = "Finalizada"
      statusBadge.className = "px-2 inline-flex text-xs leading-5 font-semibold rounded-full bg-green-100 text-green-700"
      
      // Atualizar a célula de data de fim
      const endDateCell = row.cells[4]
      endDateCell.textContent = new Date().toLocaleString("pt-BR", {
        day: "2-digit",
        month: "2-digit",
        year: "numeric",
        hour: "2-digit",
        minute: "2-digit",
      })
      
      // Remover o botão de finalizar viagem
      const dropdownMenu = event.currentTarget.closest("[data-dropdown-target='menu']")
      event.currentTarget.remove()
      dropdownMenu.classList.add("hidden")
    }
    
    // Se for um card, atualizar o card também
    const card = document.querySelector(`[data-tabs-target='content'][data-tab='cards'] > div > div[data-status='in_progress']`)
    if (card && card.querySelector(`button[data-trip-id='${tripId}']`)) {
      card.dataset.status = "completed"
      
      // Atualizar o badge de status
      const statusBadge = card.querySelector("span.inline-flex")
      statusBadge.textContent = "Finalizada"
      statusBadge.className = "inline-flex items-center px-2.5 py-0.5 rounded-full text-xs font-medium mb-2 bg-green-100 text-green-700"
      
      // Atualizar o cabeçalho do card
      const cardHeader = card.querySelector("div.p-4").firstElementChild
      cardHeader.className = "p-4 bg-gradient-to-r from-green-50 to-emerald-50"
      
      // Substituir o botão de finalizar pelo botão de detalhes
      const buttonContainer = card.querySelector("button[data-action='trips#finishTrip']").parent
      buttonContainer.innerHTML = `
        <button
          data-action="trips#showDetails"
          data-trip-id="${tripId}"
          class="w-full py-2 px-4 bg-emerald-600 hover:bg-emerald-700 text-white rounded-md shadow-sm flex items-center justify-center"
        >
          ${lucideIcon("file-text", "mr-2 h-4 w-4")}
          Ver detalhes
        </button>
      `
    }
  }
}