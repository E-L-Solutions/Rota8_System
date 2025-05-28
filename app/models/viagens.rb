class Viagem < ApplicationRecord
  self.table_name = 'viagens'
  
  belongs_to :rota
  has_many :usuarios_viagens, dependent: :destroy
  has_many :usuarios, through: :usuarios_viagens
  has_many :checkins, dependent: :destroy
  has_many :despesas, dependent: :destroy
  has_many :ocorrencias, dependent: :destroy
  
  validates :data_inicio, presence: true
  validates :status, presence: true, inclusion: { in: %w[planejada ativa concluida cancelada] }
  
  scope :ativas, -> { where(status: 'ativa') }
  scope :hoje, -> { where(data_inicio: Date.current.beginning_of_day..Date.current.end_of_day) }
  
  def duracao
    return nil unless data_inicio
    
    if status == 'concluida' && updated_at
      ((updated_at - data_inicio) / 1.hour).round(2)
    elsif status == 'ativa'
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
