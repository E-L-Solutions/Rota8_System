class Rota < ApplicationRecord
  self.table_name = 'rotas'
  
  has_many :pontos_rotas, dependent: :destroy
  has_many :pontos, through: :pontos_rotas
  has_many :viagens, dependent: :destroy
  
  validates :nome_rota, presence: true, length: { minimum: 2, maximum: 100 }
  
  scope :ativas, -> { joins(:viagens).where(viagens: { status: 'ativa' }).distinct }
  
  def total_pontos
    pontos.count
  end
  
  def viagens_ativas
    viagens.where(status: 'ativa')
  end
end
