class Viagem < ApplicationRecord
  self.table_name = "viagens"

  belongs_to :rota
  has_many :usuarios_viagens, class_name: 'UsuarioViagem', dependent: :destroy
  has_many :usuarios, through: :usuarios_viagens
  has_many :checkins
  has_many :ocorrencias
  has_many :despesas

  validates :status, inclusion: { in: %w[planejada em_andamento concluida cancelada], 
                                 message: "deve ser planejada, em_andamento, concluida ou cancelada" }

  # Scopes para status (usando strings)
  scope :planejadas, -> { where(status: 'planejada') }
  scope :em_andamento, -> { where(status: 'em_andamento') }
  scope :concluidas, -> { where(status: 'concluida') }
  scope :canceladas, -> { where(status: 'cancelada') }
  
  def status_texto
    case status
    when 'planejada'
      'Planejada'
    when 'em_andamento'
      'Em Andamento'
    when 'concluida'
      'Concluída'
    when 'cancelada'
      'Cancelada'
    else
      'Indefinido'
    end
  end
  
  def status_cor
    case status
    when 'planejada'
      'text-blue-600'
    when 'em_andamento'
      'text-green-600'
    when 'concluida'
      'text-gray-600'
    when 'cancelada'
      'text-red-600'
    else
      'text-gray-600'
    end
  end

  # Métodos para confirmação de exclusão
  def dependency_summary
    dependencies = []
    dependencies << "#{checkins.count} check-in(s)" if checkins.count > 0
    dependencies << "#{ocorrencias.count} ocorrência(s)" if ocorrencias.count > 0
    dependencies << "#{despesas.count} despesa(s)" if despesas.count > 0
    dependencies.join(", ")
  end

  def destroy
    # Remover as associações diretamente relacionadas
    usuarios_viagens.destroy_all
    checkins.destroy_all
    ocorrencias.destroy_all
    despesas.destroy_all

    super
  end
end
