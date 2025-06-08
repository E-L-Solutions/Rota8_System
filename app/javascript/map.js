import * as L from "leaflet"

document.addEventListener("DOMContentLoaded", () => {
  const latInput = document.getElementById("latitude-input");
  const lngInput = document.getElementById("longitude-input");
  const locationButton = document.getElementById("get-location-btn");

  const defaultLat = -14.2350;
  const defaultLng = -51.9253;

  const initialLat = parseFloat(latInput.value) || defaultLat;
  const initialLng = parseFloat(lngInput.value) || defaultLng;
  const initialZoom = (latInput.value && lngInput.value) ? 15 : 5;

  const map = L.map('map-container').setView([initialLat, initialLng], initialZoom);

  L.tileLayer('https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png', {
    attribution: '&copy; OpenStreetMap contributors',
    maxZoom: 19
  }).addTo(map);

  let marker = L.marker([initialLat, initialLng], { draggable: true }).addTo(map);

  marker.on('dragend', function () {
    const position = marker.getLatLng();
    latInput.value = position.lat.toFixed(7);
    lngInput.value = position.lng.toFixed(7);
  });

  map.on('click', function (event) {
    marker.setLatLng(event.latlng);
    latInput.value = event.latlng.lat.toFixed(7);
    lngInput.value = event.latlng.lng.toFixed(7);
  });

  latInput.addEventListener('change', () => updateMap());
  lngInput.addEventListener('change', () => updateMap());

  function updateMap() {
    const lat = parseFloat(latInput.value);
    const lng = parseFloat(lngInput.value);
    if (!isNaN(lat) && !isNaN(lng)) {
      marker.setLatLng([lat, lng]);
      map.setView([lat, lng], 15);
    }
  }

  if (locationButton) {
    locationButton.addEventListener("click", () => {
      if (navigator.geolocation) {
        locationButton.disabled = true;
        locationButton.innerText = "Obtendo localização...";

        navigator.geolocation.getCurrentPosition(
          (position) => {
            const { latitude, longitude } = position.coords;
            latInput.value = latitude.toFixed(7);
            lngInput.value = longitude.toFixed(7);
            marker.setLatLng([latitude, longitude]);
            map.setView([latitude, longitude], 15);
            locationButton.disabled = false;
            locationButton.innerText = "Usar Minha Localização";
          },
          (error) => {
            alert("Erro ao obter localização: " + error.message);
            locationButton.disabled = false;
            locationButton.innerText = "Usar Minha Localização";
          }
        );
      } else {
        alert("Geolocalização não suportada.");
      }
    });
  }

  setTimeout(() => map.invalidateSize(), 100);
});
