class Viagem < ApplicationRecord
  self.table_name = 'viagens'
  
  belongs_to :rota
  has_many :usuarios_viagens, dependent: :destroy
  has_many :usuarios, through: :usuarios_viagens
  has_many :checkins, dependent: :destroy
  has_many :despesas, dependent: :destroy
  has_many :ocorrencias, dependent: :destroy
  
  validates :data_inicio, presence: true
  validates :status, presence: true
  
  scope :ativas, -> { where(status: ['ativa', 'em_andamento']) }
  scope :hoje, -> { where(data_inicio: Date.current.beginning_of_day..Date.current.end_of_day) }
  scope :finalizadas, -> { where(status: 'finalizada') }

  # enum status: {
  #   planejada: 'planejada',
  #   ativa: 'ativa', 
  #   em_andamento: 'em_andamento',
  #   finalizada: 'finalizada',
  #   cancelada: 'cancelada'
  # }
  
  def duracao
    return nil unless data_inicio
    
    if status == 'finalizada' && updated_at
      ((updated_at - data_inicio) / 1.hour).round(2)
    elsif status == 'ativa' || status == 'em_andamento'
      ((Time.current - data_inicio) / 1.hour).round(2)
    end
  end
  
  def total_despesas
    despesas.sum(:valor)
  end
  
  def total_coletado
    checkins.sum(:quantia_coletada)
  end
end
