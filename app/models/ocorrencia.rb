class Ocorrencia < ApplicationRecord
  belongs_to :viagem

  validates :tipo, presence: true
  validates :hora_ocorrencia, presence: true
end
