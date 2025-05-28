class Despesa < ApplicationRecord
  belongs_to :viagem

  validates :tipo, presence: true
  validates :valor, presence: true, numericality: { greater_than: 0 }
  validates :data_despesa, presence: true

  # enum tipo: {
  #   combustivel: 'combustivel',
  #   manutencao: 'manutencao',
  #   alimentacao: 'alimentacao',
  #   pedagio: 'pedagio',
  #   estacionamento: 'estacionamento',
  #   outros: 'outros'
  # }

  scope :por_tipo, ->(tipo) { where(tipo: tipo) }
  scope :hoje, -> { where(data_despesa: Date.current.beginning_of_day..Date.current.end_of_day) }
  scope :este_mes, -> { where(data_despesa: Date.current.beginning_of_month..Date.current.end_of_month) }
end
