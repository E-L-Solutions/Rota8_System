class Viagem < ApplicationRecord
  self.table_name = "viagens"
  
  belongs_to :rota
  has_many :checkins, dependent: :destroy
  has_many :ocorrencias, dependent: :destroy
  has_many :despesas, dependent: :destroy
  
  validates :rota_id, presence: true
  validates :data_inicio, presence: true
  validates :status, presence: true
  
  # Métodos para obter usuários associados
  def usuarios
    Usuario.joins("INNER JOIN usuarios_viagens ON usuarios.id = usuarios_viagens.usuario_id")
          .where("usuarios_viagens.viagem_id = ?", id)
  end
  
  def usuarios_ativos
    Usuario.joins("INNER JOIN usuarios_viagens ON usuarios.id = usuarios_viagens.usuario_id")
          .where("usuarios_viagens.viagem_id = ? AND usuarios_viagens.data_saida IS NULL", id)
  end
  
  def motoristas
    Usuario.joins("INNER JOIN usuarios_viagens ON usuarios.id = usuarios_viagens.usuario_id")
          .where("usuarios_viagens.viagem_id = ? AND usuarios_viagens.papel = 'motorista'", id)
  end
  
  def cobradores
    Usuario.joins("INNER JOIN usuarios_viagens ON usuarios.id = usuarios_viagens.usuario_id")
          .where("usuarios_viagens.viagem_id = ? AND usuarios_viagens.papel = 'cobrador'", id)
  end
  
  def supervisores
    Usuario.joins("INNER JOIN usuarios_viagens ON usuarios.id = usuarios_viagens.usuario_id")
          .where("usuarios_viagens.viagem_id = ? AND usuarios_viagens.papel = 'supervisor'", id)
  end
  
  # Método para verificar se um usuário pertence à viagem
  def usuario_pertence?(usuario_id)
    ActiveRecord::Base.connection.select_value(
      "SELECT EXISTS(SELECT 1 FROM usuarios_viagens WHERE usuario_id = #{usuario_id} AND viagem_id = #{id})"
    ) == 1
  end
  
  # Método para obter o nome da viagem (usando a rota)
  def nome
    rota ? rota.nome_rota : "Viagem ##{id}"
  end
  
  # Método para obter a data de fim (última data de check-in ou nil)
  def data_fim
    ultimo_checkin = checkins.order(hora_checkin: :desc).first
    ultimo_checkin&.hora_checkin
  end
  
  # Método para obter texto amigável do status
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
      status.to_s.humanize
    end
  end
  
  # Estatísticas da viagem
  def total_coletado
    checkins.sum(:quantia_coletada) || 0
  end
  
  def total_despesas
    despesas.sum(:valor) || 0
  end
  
  def lucro
    total_coletado - total_despesas
  end
 
  def funcionarios_ativos
    usuarios.where(status: 'ativo').select(&:funcionario?) # Filtra apenas os usuários com status 'ativo' e tipo 'funcionario'
  end
  
  def progresso_checkins
    total_pontos = rota ? rota.pontos.count : 0
    checkins_concluidos = checkins.count
    
    total_pontos > 0 ? ((checkins_concluidos.to_f / total_pontos) * 100).round : 0
  end
end
