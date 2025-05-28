class Ponto < ApplicationRecord
  has_many :pontos_rotas, dependent: :destroy
  has_many :rotas, through: :pontos_rotas
  has_many :mesas, dependent: :destroy
  has_many :checkins, dependent: :destroy
  
  validates :nome_cliente, presence: true, length: { minimum: 2 }
  validates :endereco, presence: true
  validates :quantia_esperada, presence: true, numericality: { greater_than: 0 }
  validates :latitude, :longitude, presence: true, numericality: true
  validates :status, inclusion: { in: %w[ativo inativo pendente] }
  
  scope :ativos, -> { where(status: 'ativo') }
  scope :por_regiao, ->(lat, lng, raio) { 
    where("latitude BETWEEN ? AND ? AND longitude BETWEEN ? AND ?", 
          lat - raio, lat + raio, lng - raio, lng + raio) 
  }
end
