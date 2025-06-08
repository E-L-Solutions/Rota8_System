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

  # Métodos para confirmação de exclusão
  def can_be_deleted?
    !has_active_dependencies?
  end

  def has_active_dependencies?
    # Verifica se há viagens ativas usando este ponto
    viagens_ativas = Viagem.joins(rota: :pontos_rotas)
                         .where(pontos_rotas: { ponto_id: id })
                         .where(status: ['em_andamento', 'planejada'])
                         .exists?
    viagens_ativas
  end

  def dependency_summary
    dependencies = []
    dependencies << "#{mesas.count} mesa(s)" if mesas.count > 0
    dependencies << "#{checkins.count} check-in(s)" if checkins.count > 0
    dependencies << "#{pontos_rotas.count} associação(ões) com rota(s)" if pontos_rotas.count > 0
    dependencies.join(", ")
  end

  def deletion_warning_message
    if has_active_dependencies?
      "Este ponto não pode ser excluído pois está sendo usado em viagens ativas."
    elsif dependency_summary.present?
      "Este ponto possui #{dependency_summary}. Todos estes registros serão excluídos permanentemente junto com o ponto."
    else
      "Este ponto será excluído permanentemente."
    end
  end
end
