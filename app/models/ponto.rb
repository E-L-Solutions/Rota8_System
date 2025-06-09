class Ponto < ApplicationRecord
  has_many :mesas
  has_many :checkins
  has_many :pontos_rotas, class_name: 'PontoRota'
  has_many :rotas, through: :pontos_rotas

  validates :nome_cliente, presence: true
  validates :endereco, presence: true
  validates :status, inclusion: { in: %w[ativo inativo manutencao], 
                                 message: "deve ser ativo, inativo ou manutencao" }

  # Scopes para status (usando strings)
  scope :ativos, -> { where(status: 'ativo') }
  scope :inativos, -> { where(status: 'inativo') }
  scope :em_manutencao, -> { where(status: 'manutencao') }
  
  def status_texto
    case status
    when 'ativo'
      'Ativo'
    when 'inativo'
      'Inativo'
    when 'manutencao'
      'Em Manutenção'
    else
      'Indefinido'
    end
  end

  def has_active_dependencies?
    # Verificar se o ponto está sendo usado em viagens ativas
    rotas.joins(:viagens).where(viagens: { status: 'ativa' }).exists?
  end
end
