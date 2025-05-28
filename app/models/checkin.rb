class Checkin < ApplicationRecord
  belongs_to :viagem
  belongs_to :ponto

  validates :hora_checkin, presence: true
  validates :quantia_coletada, presence: true, numericality: { greater_than_or_equal_to: 0 }
  validates :forma_pagamento, presence: true
  validates :status, presence: true

  enum status: {
    pendente: 'pendente',
    concluido: 'concluido',
    cancelado: 'cancelado'
  }

  enum forma_pagamento: {
    dinheiro: 'dinheiro',
    pix: 'pix',
    cartao: 'cartao',
    transferencia: 'transferencia'
  }

  scope :concluidos, -> { where(status: 'concluido') }
  scope :hoje, -> { where(hora_checkin: Date.current.beginning_of_day..Date.current.end_of_day) }

  def duracao_checkin
    return nil unless hora_checkin && hora_checkout
    ((hora_checkout - hora_checkin) / 1.hour).round(2)
  end
end
