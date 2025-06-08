class Rota < ApplicationRecord
  self.table_name = 'rotas'
  
  has_many :pontos_rotas, class_name: 'PontoRota', dependent: :destroy
  has_many :pontos, through: :pontos_rotas
  has_many :viagens, class_name: 'Viagem', dependent: :destroy

  validates :nome_rota, presence: true

  # Métodos para retornar os pontos ordenados (exemplo ordenando pelo campo 'created_at')
  def pontos_ordenados
    pontos.order(:created_at)  # Altere aqui conforme a ordenação desejada
  end

  # Métodos para confirmação de exclusão
  def can_be_deleted?
    !has_active_dependencies?
  end

  def has_active_dependencies?
    viagens.where(status: ['em_andamento', 'planejada']).exists?
  end

  def dependency_summary
    dependencies = []
    dependencies << "#{viagens.count} viagem(ns)" if viagens.count > 0
    dependencies << "#{pontos_rotas.count} associação(ões) com ponto(s)" if pontos_rotas.count > 0
    dependencies.join(", ")
  end

  def deletion_warning_message
    if has_active_dependencies?
      "Esta rota não pode ser excluída pois possui viagens ativas."
    elsif dependency_summary.present?
      "Esta rota possui #{dependency_summary}. Todos estes registros serão excluídos permanentemente junto com a rota."
    else
      "Esta rota será excluída permanentemente."
    end
  end
end
