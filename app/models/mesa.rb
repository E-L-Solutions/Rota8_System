class Mesa < ApplicationRecord
  belongs_to :ponto

  validates :numero_mesa, presence: true
  validates :situacao, inclusion: { in: %w[disponivel alugada em_manutencao], 
                                   message: "deve ser disponivel, alugada ou em_manutencao" }

  # Scopes para situação (usando strings)
  scope :disponiveis, -> { where(situacao: 'disponivel') }
  scope :alugadas, -> { where(situacao: 'alugada') }
  scope :em_manutencao, -> { where(situacao: 'em_manutencao') }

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
      'bg-green-100 text-green-800'
    when 'alugada'
      'bg-blue-100 text-blue-800'
    when 'em_manutencao'
      'bg-amber-100 text-amber-800'
    else
      'bg-gray-100 text-gray-800'
    end
  end

  def status_cor
    case status
    when 'ativo'
      'bg-green-100 text-green-800'
    when 'inativo'
      'bg-gray-100 text-gray-800'
    else
      'bg-gray-100 text-gray-800'
    end
  end

  # Métodos para confirmação de exclusão
  def dependency_summary
    dependencies = []
    checkins_count = Checkin.where(mesa_id: id).count
    dependencies << "#{checkins_count} check-in(s)" if checkins_count > 0
    dependencies.join(", ")
  end

  def deletion_warning_message
    if dependency_summary.present?
      "Esta mesa possui #{dependency_summary}. Todos estes registros serão excluídos permanentemente junto com a mesa."
    else
      "Esta mesa será excluída permanentemente."
    end
  end
end
