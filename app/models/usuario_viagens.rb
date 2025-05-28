class UsuarioViagem < ApplicationRecord
  belongs_to :usuario
  belongs_to :viagem

  validates :papel, presence: true
  validates :data_entrada, presence: true
end
