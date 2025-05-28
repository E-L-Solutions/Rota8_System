class Mesa < ApplicationRecord
  belongs_to :ponto
  has_many :checkins, through: :ponto

  validates :numero_mesa, presence: true, numericality: { only_integer: true, greater_than: 0 }
  validates :status, presence: true
  validates :numero_mesa, uniqueness: { scope: :ponto_id, message: "já existe neste ponto" }

  enum status: {
    ativa: 'ativa',
    inativa: 'inativa',
    manutencao: 'manutencao'
  }

  scope :ativas, -> { where(status: 'ativa') }
  scope :por_ponto, ->(ponto_id) { where(ponto_id: ponto_id) }

  def identificacao
    "Mesa #{numero_mesa} - #{ponto.nome_cliente}"
  end
end
