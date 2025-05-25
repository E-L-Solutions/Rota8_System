// app/javascript/controllers/points_controller.js
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["searchInput", "statusFilter", "tableBody", "historyModal", "historyTitle", "historyContent"]
  
  connect() {
    // Dados de exemplo para o histórico
    this.maintenanceHistory = [
      { date: "10/04/2023", type: "Troca de feltro", technician: "Carlos Silva", cost: 350 },
      { date: "25/02/2023", type: "Nivelamento", technician: "Carlos Silva", cost: 150 },
      { date: "10/01/2023", type: "Troca de borrachas", technician: "Ana Oliveira", cost: 200 },
      { date: "15/11/2022", type: "Manutenção geral", technician: "Carlos Silva", cost: 400 },
      { date: "20/09/2022", type: "Troca de tacos", technician: "Ana Oliveira", cost: 250 },
    ]
    
    this.usageHistory = [
      { date: "15/04/2023", duration: "3 horas", revenue: 180, customer: "Grupo A" },
      { date: "12/04/2023", duration: "2 horas", revenue: 120, customer: "Grupo B" },
      { date: "10/04/2023", duration: "4 horas", revenue: 240, customer: "Grupo C" },
    ]
  }
  
  search() {
    const searchTerm = this.searchInputTarget.value.toLowerCase()
    const statusFilter = this.statusFilterTarget.value
    
    this.filterTable(searchTerm, statusFilter)
  }
  
  filter() {
    const searchTerm = this.searchInputTarget.value.toLowerCase()
    const statusFilter = this.statusFilterTarget.value
    
    this.filterTable(searchTerm, statusFilter)
  }
  
  filterTable(searchTerm, statusFilter) {
    const rows = this.tableBodyTarget.querySelectorAll("tr")
    
    rows.forEach(row => {
      const name = row.cells[0].textContent.toLowerCase()
      const location = row.cells[1].textContent.toLowerCase()
      const status = row.dataset.status
      
      const matchesSearch = name.includes(searchTerm) || location.includes(searchTerm)
      const matchesStatus = statusFilter === "all" || status === statusFilter
      
      row.classList.toggle("hidden", !(matchesSearch && matchesStatus))
    })
  }
  
  showHistory(event) {
    const tableId = event.currentTarget.dataset.tableId
    const tableName = event.currentTarget.closest("tr").cells[0].textContent
    
    this.historyTitleTarget.textContent = tableName
    
    // Gerar o conteúdo do histórico
    let content = `
      <div>
        <h3 class="text-lg font-medium mb-2 text-emerald-700">Manutenções Recentes</h3>
        <table class="min-w-full divide-y divide-gray-200">
          <thead class="bg-gradient-to-r from-emerald-50 to-emerald-100">
            <tr>
              <th class="px-4 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Data</th>
              <th class="px-4 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Tipo</th>
              <th class="px-4 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Técnico</th>
              <th class="px-4 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Custo</th>
            </tr>
          </thead>
          <tbody class="bg-white divide-y divide-gray-200">
    `
    
    this.maintenanceHistory.forEach(maintenance => {
      content += `
        <tr class="hover:bg-gray-50 transition-colors">
          <td class="px-4 py-4 whitespace-nowrap text-sm text-gray-500">${maintenance.date}</td>
          <td class="px-4 py-4 whitespace-nowrap text-sm text-gray-500">${maintenance.type}</td>
          <td class="px-4 py-4 whitespace-nowrap text-sm text-gray-500">${maintenance.technician}</td>
          <td class="px-4 py-4 whitespace-nowrap text-sm text-gray-500">R$ ${maintenance.cost}</td>
        </tr>
      `
    })
    
    content += `
          </tbody>
        </table>
      </div>
      
      <div class="mt-6">
        <h3 class="text-lg font-medium mb-2 text-emerald-700">Histórico de Uso</h3>
        <table class="min-w-full divide-y divide-gray-200">
          <thead class="bg-gradient-to-r from-emerald-50 to-emerald-100">
            <tr>
              <th class="px-4 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Data</th>
              <th class="px-4 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Duração</th>
              <th class="px-4 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Cliente</th>
              <th class="px-4 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Receita</th>
            </tr>
          </thead>
          <tbody class="bg-white divide-y divide-gray-200">
    `
    
    this.usageHistory.forEach(usage => {
      content += `
        <tr class="hover:bg-gray-50 transition-colors">
          <td class="px-4 py-4 whitespace-nowrap text-sm text-gray-500">${usage.date}</td>
          <td class="px-4 py-4 whitespace-nowrap text-sm text-gray-500">${usage.duration}</td>
          <td class="px-4 py-4 whitespace-nowrap text-sm text-gray-500">${usage.customer}</td>
          <td class="px-4 py-4 whitespace-nowrap text-sm text-gray-500">R$ ${usage.revenue}</td>
        </tr>
      `
    })
    
    content += `
          </tbody>
        </table>
      </div>
    `
    
    this.historyContentTarget.innerHTML = content
    this.historyModalTarget.classList.remove("hidden")
  }
  
  closeHistoryModal() {
    this.historyModalTarget.classList.add("hidden")
  }
  
  changeStatus(event) {
    const tableId = event.currentTarget.dataset.tableId
    const newStatus = event.currentTarget.dataset.status
    
    // Em um aplicativo real, você enviaria uma solicitação AJAX para atualizar o status
    // Para este exemplo, vamos apenas atualizar a interface
    const row = event.currentTarget.closest("tr")
    row.dataset.status = newStatus
    
    const statusCell = row.cells[5]
    const statusBadge = statusCell.querySelector("span")
    
    if (newStatus === "active") {
      statusBadge.textContent = "Ativa"
      statusBadge.className = "px-2 inline-flex text-xs leading-5 font-semibold rounded-full bg-emerald-100 text-emerald-700 hover:bg-emerald-200"
    } else {
      statusBadge.textContent = "Em manutenção"
      statusBadge.className = "px-2 inline-flex text-xs leading-5 font-semibold rounded-full bg-amber-100 text-amber-700 hover:bg-amber-200"
    }
    
    // Atualizar o botão de ação
    const actionButton = event.currentTarget
    if (newStatus === "active") {
      actionButton.textContent = "Marcar em manutenção"
      actionButton.dataset.status = "inactive"
    } else {
      actionButton.textContent = "Marcar como ativa"
      actionButton.dataset.status = "active"
    }
    
    // Fechar o dropdown
    const dropdownMenu = event.currentTarget.closest("[data-dropdown-target='menu']")
    dropdownMenu.classList.add("hidden")
  }
}