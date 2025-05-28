class Ocorrencia < ApplicationRecord
  self.table_name = 'ocorrencias'
  
  belongs_to :viagem
  
  validates :tipo, presence: true
  validates :hora_ocorrencia, presence: true
  validates :descricao, presence: true, length: { minimum: 10 }
  
  scope :por_tipo, ->(tipo) { where(tipo: tipo) }
  scope :recentes, -> { order(hora_ocorrencia: :desc) }
  
  TIPOS = %w[acidente atraso problema_veiculo problema_rota outro].freeze
  
  validates :tipo, inclusion: { in: TIPOS }
end
