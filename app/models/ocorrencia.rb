class Ocorrencia < ApplicationRecord
  belongs_to :viagem

  validates :tipo, presence: true
  validates :hora_ocorrencia, presence: true
  validates :descricao, presence: true

  scope :por_tipo, ->(tipo) { where(tipo: tipo) }
  scope :recentes, -> { order(hora_ocorrencia: :desc) }

  enum tipo: {
    incidente: 'incidente',
    manutencao: 'manutencao',
    observacao: 'observacao',
    problema_tecnico: 'problema_tecnico'
  }
end
