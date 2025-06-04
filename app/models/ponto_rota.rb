class PontoRota < ApplicationRecord
  self.table_name = 'pontos_rotas'
  
  belongs_to :rota
  belongs_to :ponto

  validates :sequencia, presence: true, uniqueness: { scope: :rota_id }

  scope :ordenados, -> { order(:sequencia) }
end
