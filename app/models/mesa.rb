class Mesa < ApplicationRecord
  belongs_to :ponto

  validates :numero_mesa, presence: true, numericality: { only_integer: true }
  validates :status, presence: true
end
