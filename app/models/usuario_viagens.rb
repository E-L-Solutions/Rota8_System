class UsuarioViagem < ApplicationRecord
  self.table_name = 'usuarios_viagens'

  belongs_to :usuario, class_name: 'Usuario'
  belongs_to :viagem, class_name: 'Viagem'

  validates :usuario_id, presence: true
  validates :viagem_id, presence: true
  validates :usuario_id, uniqueness: { scope: :viagem_id, message: "já está associado a esta viagem" }

  enum papel: {
    motorista: 'motorista',
    cobrador: 'cobrador',
    supervisor: 'supervisor',
    operador: 'operador'
  }, _prefix: true

  scope :ativos, -> { where(data_saida: nil) }
  scope :por_papel, ->(papel) { where(papel: papel) }
  scope :por_usuario, ->(usuario_id) { where(usuario_id: usuario_id) }
  scope :por_viagem, ->(viagem_id) { where(viagem_id: viagem_id) }

  def ativo?
    data_saida.nil?
  end

  def inativo?
    !ativo?
  end
end
