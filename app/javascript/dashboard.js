import { Chart } from "@/components/ui/chart"
document.addEventListener("DOMContentLoaded", () => {
  // Inicializar gráficos
  initCharts()

  // Inicializar mapa se o elemento existir
  if (document.getElementById("map")) {
    initMap()
  }

  // Inicializar carrossel
  initCarousel()
})

// Função para inicializar os gráficos
function initCharts() {
  // Gráfico de status das mesas
  if (document.getElementById("mesasChart")) {
    const ctx = document.getElementById("mesasChart").getContext("2d")
    const data = JSON.parse(document.getElementById("mesasChart").dataset.stats)

    new Chart(ctx, {
      type: "doughnut",
      data: {
        labels: ["Disponíveis", "Alugadas", "Em Manutenção"],
        datasets: [
          {
            data: [data.disponiveis, data.alugadas, data.manutencao],
            backgroundColor: ["#10b981", "#3b82f6", "#f59e0b"],
            borderWidth: 0,
          },
        ],
      },
      options: {
        responsive: true,
        maintainAspectRatio: false,
        plugins: {
          legend: {
            position: "bottom",
            labels: {
              usePointStyle: true,
              padding: 20,
            },
          },
        },
        cutout: "70%",
      },
    })
  }

  // Gráfico financeiro
  if (document.getElementById("financeiroChart")) {
    const ctx = document.getElementById("financeiroChart").getContext("2d")
    const data = JSON.parse(document.getElementById("financeiroChart").dataset.stats)

    new Chart(ctx, {
      type: "bar",
      data: {
        labels: ["Coletas", "Despesas", "Lucro"],
        datasets: [
          {
            data: [data.coletas, data.despesas, data.lucro],
            backgroundColor: ["#10b981", "#ef4444", data.lucro >= 0 ? "#10b981" : "#ef4444"],
            borderWidth: 0,
            borderRadius: 4,
          },
        ],
      },
      options: {
        responsive: true,
        maintainAspectRatio: false,
        plugins: {
          legend: {
            display: false,
          },
        },
        scales: {
          y: {
            beginAtZero: true,
            grid: {
              display: true,
              color: "rgba(0, 0, 0, 0.05)",
            },
          },
          x: {
            grid: {
              display: false,
            },
          },
        },
      },
    })
  }

  // Gráfico de viagens por status
  if (document.getElementById("viagensChart")) {
    const ctx = document.getElementById("viagensChart").getContext("2d")
    const data = JSON.parse(document.getElementById("viagensChart").dataset.stats)

    new Chart(ctx, {
      type: "pie",
      data: {
        labels: ["Ativas", "Planejadas", "Concluídas"],
        datasets: [
          {
            data: [data.ativas, data.planejadas, data.concluidas],
            backgroundColor: ["#3b82f6", "#f59e0b", "#10b981"],
            borderWidth: 0,
          },
        ],
      },
      options: {
        responsive: true,
        maintainAspectRatio: false,
        plugins: {
          legend: {
            position: "bottom",
            labels: {
              usePointStyle: true,
              padding: 20,
            },
          },
        },
      },
    })
  }
}

// Função para inicializar o mapa
function initMap() {
  // Check if L is defined, if not, try to import leaflet
  if (typeof L === "undefined") {
    console.error("Leaflet is not loaded. Please ensure Leaflet is properly set up.")
    return
  }

  // Criar mapa centrado no Brasil
  const map = L.map("map").setView([-15.7801, -47.9292], 4)

  // Adicionar camada de mapa
  L.tileLayer("https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png", {
    attribution: '&copy; <a href="https://www.openstreetmap.org/copyright">OpenStreetMap</a> contributors',
  }).addTo(map)

  // Obter dados de rotas do elemento data
  const rotasData = JSON.parse(document.getElementById("map").dataset.rotas || "[]")

  // Adicionar rotas ao mapa
  rotasData.forEach((rota) => {
    // Criar marcadores para cada ponto
    rota.pontos.forEach((ponto) => {
      L.marker([ponto.latitude, ponto.longitude]).addTo(map).bindPopup(`<b>${ponto.nome}</b><br>${ponto.endereco}`)
    })

    // Criar linha conectando os pontos
    const latlngs = rota.pontos.map((ponto) => [ponto.latitude, ponto.longitude])
    L.polyline(latlngs, { color: "#10b981", weight: 3 }).addTo(map)
  })
}

// Função para inicializar o carrossel
function initCarousel() {
  const carousel = document.querySelector(".carousel")
  if (!carousel) return

  const slides = carousel.querySelectorAll(".carousel-slide")
  const prevBtn = carousel.querySelector(".carousel-prev")
  const nextBtn = carousel.querySelector(".carousel-next")
  let currentSlide = 0

  // Função para mostrar slide atual
  function showSlide(index) {
    slides.forEach((slide, i) => {
      slide.style.display = i === index ? "block" : "none"
    })
  }

  // Mostrar primeiro slide
  showSlide(currentSlide)

  // Evento para próximo slide
  nextBtn.addEventListener("click", () => {
    currentSlide = (currentSlide + 1) % slides.length
    showSlide(currentSlide)
  })

  // Evento para slide anterior
  prevBtn.addEventListener("click", () => {
    currentSlide = (currentSlide - 1 + slides.length) % slides.length
    showSlide(currentSlide)
  })
}
