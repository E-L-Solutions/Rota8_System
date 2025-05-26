class PontoRota < ApplicationRecord
  belongs_to :rota
  belongs_to :ponto

  validates :sequencia, presence: true, numericality: { only_integer: true }
end
