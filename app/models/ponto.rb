class Ponto < ApplicationRecord
  self.table_name = 'pontos'
  
  has_many :pontos_rotas, dependent: :destroy
  has_many :rotas, through: :pontos_rotas
  has_many :mesas, dependent: :destroy
  has_many :checkins, dependent: :destroy
  
  validates :nome_cliente, presence: true, length: { minimum: 2, maximum: 100 }
  validates :cpf_cnpj, presence: true, uniqueness: true
  validates :endereco, presence: true
  validates :telefone, presence: true
  validates :quantia_esperada, presence: true, numericality: { greater_than: 0 }
  validates :status, inclusion: { in: %w[ativo inativo pendente] }
  validates :latitude, :longitude, presence: true, numericality: true
  
  scope :ativos, -> { where(status: 'ativo') }
  scope :por_regiao, ->(lat, lng, raio = 10) { 
    where("latitude BETWEEN ? AND ? AND longitude BETWEEN ? AND ?", 
          lat - raio, lat + raio, lng - raio, lng + raio) 
  }
  
  def endereco_completo
    endereco
  end
  
  def total_mesas
    mesas.count
  end
end
