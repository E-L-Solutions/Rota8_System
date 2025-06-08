import { Controller } from "@hotwired/stimulus"
import L from "leaflet"

export default class extends Controller {
  static targets = ["latitude", "longitude", "endereco"]

  connect() {
    const defaultLat = -14.2350
    const defaultLng = -51.9253

    const lat = parseFloat(this.latitudeTarget.value) || defaultLat
    const lng = parseFloat(this.longitudeTarget.value) || defaultLng
    const zoom = (this.latitudeTarget.value && this.longitudeTarget.value) ? 15 : 5

    const mapElement = document.getElementById("map")
    mapElement.style.height = "400px"
    mapElement.style.width = "100%"

    this.map = L.map(mapElement).setView([lat, lng], zoom)

    L.tileLayer("https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png", {
      attribution: "&copy; OpenStreetMap contributors",
      maxZoom: 19
    }).addTo(this.map)

    this.marker = L.marker([lat, lng], { draggable: true }).addTo(this.map)

    this.marker.on("dragend", () => {
      const pos = this.marker.getLatLng()
      this.updateCoordinates(pos.lat, pos.lng)
    })

    this.map.on("click", (e) => {
      const { lat, lng } = e.latlng
      this.marker.setLatLng([lat, lng])
      this.updateCoordinates(lat, lng)
    })

    setTimeout(() => this.map.invalidateSize(), 100)
  }

  updateCoordinates(lat, lng) {
    this.latitudeTarget.value = lat.toFixed(7)
    this.longitudeTarget.value = lng.toFixed(7)
  }
}
