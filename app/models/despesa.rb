class Despesa < ApplicationRecord
  belongs_to :viagem

  validates :tipo, presence: true
  validates :valor, presence: true, numericality: true
  validates :data_despesa, presence: true
end
