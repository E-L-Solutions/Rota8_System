class Rota < ApplicationRecord
  has_many :pontos_rotas, dependent: :destroy
  has_many :pontos, through: :pontos_rotas
 has_many :viagens, class_name: 'Viagem', dependent: :destroy


  
  validates :nome_rota, presence: true, length: { minimum: 3 }
  
  scope :ativas, -> { joins(:viagens).where(viagens: { status: 'ativa' }) }
end
