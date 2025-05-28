class Rota < ApplicationRecord
  self.table_name = 'rotas'
  
  has_many :pontos_rotas, dependent: :destroy
  has_many :pontos, through: :pontos_rotas
  has_many :viagens, dependent: :destroy
  
  validates :nome_rota, presence: true, length: { minimum: 3 }
  
  scope :ativas, -> { joins(:viagens).where(viagens: { status: 'ativa' }) }
  
  def pontos_ordenados
    pontos.joins(:pontos_rotas).order('pontos_rotas.sequencia')
  end
end
