class Ponto < ApplicationRecord
  has_many :mesas, dependent: :destroy
  has_many :pontos_rotas, dependent: :destroy
  has_many :rotas, through: :pontos_rotas
  has_many :checkins, dependent: :destroy

  validates :nome_cliente, presence: true
  validates :cpf_cnpj, presence: true
  validates :endereco, presence: true
  validates :telefone, presence: true
  validates :status, presence: true
end
