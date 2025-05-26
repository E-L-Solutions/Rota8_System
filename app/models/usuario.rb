class Usuario < ApplicationRecord
  # Devise
  devise :database_authenticatable, :registerable, :recoverable, :rememberable, :validatable

  # Relacionamentos
  has_many :usuarios_viagens, foreign_key: :usuario_id
  has_many :viagens, through: :usuarios_viagens

  # Validações
  validates :nome, presence: true
  validates :tipo_usuario, presence: true
  validates :status, presence: true
end
