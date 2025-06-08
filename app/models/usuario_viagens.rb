class UsuarioViagem < ApplicationRecord
  self.table_name = 'usuarios_viagens'
  
  belongs_to :usuario
  belongs_to :viagem

  # Validação para garantir que a data_entrada seja obrigatória
  validates :data_entrada, presence: true

  enum papel: {
    motorista: 'motorista',
    cobrador: 'cobrador',
    supervisor: 'supervisor'
  }

  scope :ativos, -> { where(data_saida: nil) }
  scope :por_papel, ->(papel) { where(papel: papel) }
end
