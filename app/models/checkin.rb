class Checkin < ApplicationRecord
  belongs_to :viagem
  belongs_to :ponto

  validates :status, inclusion: { in: %w[pendente concluido cancelado], 
                                 message: "deve ser pendente, concluido ou cancelado" }
  validates :forma_pagamento, inclusion: { in: %w[dinheiro pix cartao transferencia], 
                                          message: "deve ser dinheiro, pix, cartao ou transferencia" }
  validates :quantia_coletada, presence: true, numericality: { greater_than_or_equal_to: 0 }

  # Scopes para status (usando strings)
  scope :pendentes, -> { where(status: 'pendente') }
  scope :concluidos, -> { where(status: 'concluido') }
  scope :cancelados, -> { where(status: 'cancelado') }
  scope :hoje, -> { where(hora_checkin: Date.current.all_day) }
  scope :este_mes, -> { where(hora_checkin: Date.current.beginning_of_month..Date.current.end_of_month) }
  
  def status_texto
    case status
    when 'pendente'
      'Pendente'
    when 'concluido'
      'Concluído'
    when 'cancelado'
      'Cancelado'
    else
      'Indefinido'
    end
  end

  def status_cor
    case status
    when 'pendente'
      'text-yellow-600 bg-yellow-100'
    when 'concluido'
      'text-green-600 bg-green-100'
    when 'cancelado'
      'text-red-600 bg-red-100'
    else
      'text-gray-600 bg-gray-100'
    end
  end

  def duracao_checkin
    return nil unless hora_checkin && hora_checkout
    
    Time.zone.at(hora_checkout - hora_checkin).utc.strftime("%H:%M:%S")
  end
end
