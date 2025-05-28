class Despesa < ApplicationRecord
  belongs_to :viagem

  validates :tipo, presence: true
  validates :valor, presence: true, numericality: { greater_than: 0 }
  validates :data_despesa, presence: true
end
