class Despesa < ApplicationRecord
  belongs_to :viagem

  validates :tipo, presence: true
  validates :valor, presence: true, numericality: { greater_than: 0 }
  validates :data_despesa, presence: true

  # Tipos válidos de despesa
  TIPOS_VALIDOS = %w[combustivel manutencao alimentacao pedagio estacionamento outros].freeze
  
  validates :tipo, inclusion: { in: TIPOS_VALIDOS }

  scope :por_tipo, ->(tipo) { where(tipo: tipo) }
  scope :hoje, -> { where(data_despesa: Date.current.beginning_of_day..Date.current.end_of_day) }
  scope :este_mes, -> { where(data_despesa: Date.current.beginning_of_month..Date.current.end_of_month) }
  
  def tipo_texto
    case tipo
    when 'combustivel'
      'Combustível'
    when 'manutencao'
      'Manutenção'
    when 'alimentacao'
      'Alimentação'
    when 'pedagio'
      'Pedágio'
    when 'estacionamento'
      'Estacionamento'
    when 'outros'
      'Outros'
    else
      'Indefinido'
    end
  end
  
  def tipo_cor
    case tipo
    when 'combustivel'
      'text-red-600 bg-red-100'
    when 'manutencao'
      'text-yellow-600 bg-yellow-100'
    when 'alimentacao'
      'text-green-600 bg-green-100'
    when 'pedagio'
      'text-blue-600 bg-blue-100'
    when 'estacionamento'
      'text-purple-600 bg-purple-100'
    when 'outros'
      'text-gray-600 bg-gray-100'
    else
      'text-gray-600 bg-gray-100'
    end
  end
end
