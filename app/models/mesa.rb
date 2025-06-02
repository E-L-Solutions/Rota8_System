class Mesa < ApplicationRecord
  belongs_to :ponto
  has_many :checkins, through: :ponto

  validates :numero_mesa, presence: true, numericality: { only_integer: true, greater_than: 0 }
  validates :status, presence: true
  validates :numero_mesa, uniqueness: { scope: :ponto_id, message: "já existe neste ponto" }

  # Validações para situacao
  validates :situacao, inclusion: { in: %w[disponivel alugada em_manutencao], 
                                   message: "deve ser disponivel, alugada ou em_manutencao" }

  # Scopes para situação (usando strings)
  scope :ativas, -> { where(status: 'ativa') }
  scope :por_ponto, ->(ponto_id) { where(ponto_id: ponto_id) }
  scope :disponiveis, -> { where(situacao: 'disponivel') }
  scope :alugadas, -> { where(situacao: 'alugada') }
  scope :em_manutencao, -> { where(situacao: 'em_manutencao') }

  def identificacao
    "Mesa #{numero_mesa} - #{ponto.nome_cliente}"
  end
  
  def situacao_texto
    case situacao
    when 'disponivel'
      'Disponível'
    when 'alugada'
      'Alugada'
    when 'em_manutencao'
      'Em Manutenção'
    else
      'Indefinida'
    end
  end
  
  def situacao_cor
    case situacao
    when 'disponivel'
      'text-green-600'
    when 'alugada'
      'text-blue-600'
    when 'em_manutencao'
      'text-amber-600'
    else
      'text-gray-600'
    end
  end
end
