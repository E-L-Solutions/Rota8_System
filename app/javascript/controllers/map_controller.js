import { Controller } from "@hotwired/stimulus"
import L from "leaflet"

// Controlador Stimulus dedicado para o mapa da rota
export default class extends Controller {
  static values = { pontos: Array }

  connect() {
    this.initMap()
    this.addMarkers()
  }

  initMap() {
    this.map = L.map(this.element, {
      center: [-15.7801, -47.9292], // Brasil center
      zoom: 4,
      zoomControl: true,
      attributionControl: true
    })

    L.tileLayer("https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png", {
      attribution: '&copy; OpenStreetMap contributors',
      maxZoom: 19
    }).addTo(this.map)
  }

  addMarkers() {
    if (!this.pontosValue || this.pontosValue.length === 0) {
      console.warn("Nenhum ponto para exibir")
      return
    }

    const coordenadas = []

    this.pontosValue.forEach((ponto, index) => {
      const lat = parseFloat(ponto.latitude)
      const lng = parseFloat(ponto.longitude)

      if (!isNaN(lat) && !isNaN(lng) && isFinite(lat) && isFinite(lng)) {
        const customIcon = L.divIcon({
          html: `<div class="flex items-center justify-center w-8 h-8 bg-emerald-600 text-white rounded-full text-sm font-bold shadow-lg">${ponto.ordem}</div>`,
          className: 'custom-div-icon',
          iconSize: [32, 32],
          iconAnchor: [16, 16]
        })

        const marker = L.marker([lat, lng], { icon: customIcon }).addTo(this.map)
        marker.bindPopup(`<div class="p-2"><h4>${ponto.nome}</h4><p>${ponto.endereco}</p></div>`)
        coordenadas.push([lat, lng])
      }
    })

    // Ajustar bounds
    if (coordenadas.length === 1) {
      this.map.setView(coordenadas[0], 15)
    } else if (coordenadas.length > 1) {
      const bounds = L.latLngBounds(coordenadas)
      if (bounds.isValid()) {
        this.map.fitBounds(bounds, { padding: [20, 20], maxZoom: 16 })
      } else {
        this.map.setView(coordenadas[0], 10)
      }
    }
  }
}
