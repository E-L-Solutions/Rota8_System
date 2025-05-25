class Rota < ApplicationRecord
  has_many :viagens, dependent: :destroy
  has_many :pontos_rotas, dependent: :destroy
  has_many :pontos, through: :pontos_rotas

  validates :nome_rota, presence: true
end
