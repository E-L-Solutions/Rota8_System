class Checkin < ApplicationRecord
  belongs_to :viagem
  belongs_to :ponto

  validates :hora_checkin, presence: true
  validates :status, presence: true
end
