class Mesa < ApplicationRecord
  belongs_to :ponto

  validates :numero_mesa, presence: true
  validates :status, presence: true
end
