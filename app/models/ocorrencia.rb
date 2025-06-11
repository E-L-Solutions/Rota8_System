class Ocorrencia < ApplicationRecord
  self.table_name = "ocorrencias"
  
  belongs_to :viagem

  validates :descricao, presence: true
  validates :hora_ocorrencia, presence: true
  validates :tipo, presence: true

  # Constantes para tipos válidos (usando integers conforme schema)
  TIPOS_VALIDOS = {
    'incidente' => 0,
    'manutencao' => 1,
    'observacao' => 2,
    'problema_tecnico' => 3,
    'atraso' => 4,
    'cliente_ausente' => 5,
    'acidente' => 6,
    'outros' => 7
  }.freeze

  validates :tipo, inclusion: { in: TIPOS_VALIDOS.values }

  scope :por_tipo, ->(tipo_valor) { where(tipo: tipo_valor) }
  scope :recentes, -> { order(hora_ocorrencia: :desc) }

  # Método para converter string para integer
  def tipo=(valor)
    if valor.is_a?(String) && TIPOS_VALIDOS.key?(valor)
      super(TIPOS_VALIDOS[valor])
    else
      super(valor)
    end
  end

  # Método para obter o tipo como string
  def tipo_string
    TIPOS_VALIDOS.key(tipo) || 'outros'
  end
  
  def tipo_texto
    case tipo
    when 0
      'Incidente'
    when 1
      'Manutenção'
    when 2
      'Observação'
    when 3
      'Problema Técnico'
    when 4
      'Atraso'
    when 5
      'Cliente Ausente'
    when 6
      'Acidente'
    when 7
      'Outros'
    else
      'Indefinido'
    end
  end
  
  def tipo_cor
    case tipo
    when 0 # incidente
      'text-red-600 bg-red-100'
    when 1 # manutencao
      'text-yellow-600 bg-yellow-100'
    when 2 # observacao
      'text-blue-600 bg-blue-100'
    when 3 # problema_tecnico
      'text-purple-600 bg-purple-100'
    when 4 # atraso
      'text-orange-600 bg-orange-100'
    when 5 # cliente_ausente
      'text-gray-600 bg-gray-100'
    when 6 # acidente
      'text-red-800 bg-red-200'
    when 7 # outros
      'text-gray-600 bg-gray-100'
    else
      'text-gray-600 bg-gray-100'
    end
  end
end
