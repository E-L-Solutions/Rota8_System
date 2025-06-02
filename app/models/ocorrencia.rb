class Ocorrencia < ApplicationRecord
self.table_name = "ocorrencias"
  
  belongs_to :viagem

  validates :tipo, presence: true
  validates :hora_ocorrencia, presence: true
  validates :descricao, presence: true

  scope :por_tipo, ->(tipo) { where(tipo: tipo) }
  scope :recentes, -> { order(hora_ocorrencia: :desc) }

  # Constantes para tipos válidos
  TIPOS_VALIDOS = %w[incidente manutencao observacao problema_tecnico].freeze
  
  validates :tipo, inclusion: { in: TIPOS_VALIDOS }
  
  def tipo_texto
    case tipo
    when 0, 'incidente'
      'Incidente'
    when 1, 'manutencao'
      'Manutenção'
    when 2, 'observacao'
      'Observação'
    when 3, 'problema_tecnico'
      'Problema Técnico'
    else
      'Indefinido'
    end
  end
  
  def tipo_cor
    case tipo
    when 0, 'incidente'
      'text-red-600 bg-red-100'
    when 1, 'manutencao'
      'text-yellow-600 bg-yellow-100'
    when 2, 'observacao'
      'text-blue-600 bg-blue-100'
    when 3, 'problema_tecnico'
      'text-purple-600 bg-purple-100'
    else
      'text-gray-600 bg-gray-100'
    end
  end
end
