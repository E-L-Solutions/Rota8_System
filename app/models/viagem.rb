class Viagem < ApplicationRecord
  belongs_to :rota
  has_many :usuarios_viagens, dependent: :destroy
  has_many :usuarios, through: :usuarios_viagens
  has_many :checkins, dependent: :destroy
  has_many :despesas, dependent: :destroy
  has_many :ocorrencias, dependent: :destroy

  validates :data_inicio, presence: true
  validates :status, presence: true
end
