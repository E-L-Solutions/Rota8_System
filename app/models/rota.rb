class Rota < ApplicationRecord
  self.table_name = 'rotas'
  
  has_many :pontos_rotas, class_name: 'PontoRota', dependent: :destroy
  has_many :pontos, through: :pontos_rotas
has_many :viagens, class_name: 'Viagem', dependent: :destroy

  
  validates :nome_rota, presence: true, length: { minimum: 2, maximum: 100 }
  
  scope :ativas, -> { joins(:viagens).where(viagens: { status: 'ativa' }).distinct }
  
  def total_pontos
    pontos.count
  end
  
  def viagens_ativas
    viagens.where(status: 'ativa')
  end
  
  def pontos_ordenados
    pontos_rotas.includes(:ponto).order(:sequencia).map(&:ponto)
  end
   def deletion_warning_message
    "Tem certeza de que deseja excluir a rota '#{nome_rota}'?"
  end
end
