class Usuario < ApplicationRecord
  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable, :trackable and :omniauthable
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable

  # Validações
  validates :nome, presence: { message: "Nome é obrigatório" }
  validates :tipo_usuario, presence: { message: "Tipo de usuário é obrigatório" }
  validates :status, presence: { message: "Status é obrigatório" }
  validates :email, presence: { message: "Email é obrigatório" }, 
                   uniqueness: { message: "Email já está em uso" }

  # Métodos auxiliares
  def password_required?
    # Retorna true se a senha for nova ou se a senha foi modificada
    new_record? || password.present?
  end

  # Enums para controle
  enum :tipo_usuario, { 
    admin: 'admin', 
    employee: 'employee', 
    driver: 'driver', 
    operador: 'operador' 
  }
  
  enum :status, { 
    ativo: 'ativo', 
    inativo: 'inativo' 
  }

  # Métodos auxiliares para verificação de tipo
  def admin?
    tipo_usuario == 'admin'
  end

  def employee?
    tipo_usuario == 'employee'
  end

  def driver?
    tipo_usuario == 'driver'
  end

  def operador?
    tipo_usuario == 'operador'
  end

  def funcionario?
    ['employee', 'driver', 'operador'].include?(tipo_usuario)
  end

  def pode_acessar_admin?
    admin?
  end

  def pode_acessar_funcionario?
    funcionario?
  end

  def nome_completo
    nome
  end

  def tipo_usuario_humanizado
    case tipo_usuario
    when 'admin'
      'Administrador'
    when 'employee'
      'Funcionário'
    when 'driver'
      'Motorista'
    when 'operador'
      'Operador'
    else
      tipo_usuario&.humanize
    end
  end

  def status_humanizado
    case status
    when 'ativo'
      'Ativo'
    when 'inativo'
      'Inativo'
    else
      status&.humanize
    end
  end

  # Métodos para verificar se tem viagens usando SQL direto
  def tem_viagens?
    begin
      result = ActiveRecord::Base.connection.select_value(
        "SELECT COUNT(*) FROM usuarios_viagens WHERE usuario_id = #{id}"
      )
      Rails.logger.info "=== USUARIO.TEM_VIAGENS? ==="
      Rails.logger.info "Usuario ID: #{id}"
      Rails.logger.info "Count: #{result}"
      result.to_i > 0
    rescue => e
      Rails.logger.error("Erro ao verificar viagens: #{e.message}")
      false
    end
  end

  def viagens_ativas
    begin
      viagem_ids = ActiveRecord::Base.connection.select_values(
        "SELECT viagem_id FROM usuarios_viagens WHERE usuario_id = #{id} AND data_saida IS NULL"
      )
      Viagem.where(id: viagem_ids, status: ['planejada', 'em_andamento'])
    rescue => e
      Rails.logger.error("Erro ao buscar viagens ativas: #{e.message}")
      Viagem.none
    end
  end

  def tem_viagens_ativas?
    begin
      result = ActiveRecord::Base.connection.select_value(
        "SELECT COUNT(*) FROM usuarios_viagens uv 
         JOIN viagens v ON uv.viagem_id = v.id 
         WHERE uv.usuario_id = #{id} 
         AND uv.data_saida IS NULL 
         AND v.status IN ('planejada', 'em_andamento')"
      )
      result.to_i > 0
    rescue => e
      Rails.logger.error("Erro ao verificar viagens ativas: #{e.message}")
      false
    end
  end

  # Métodos para obter viagens por status
  def minhas_viagens_ativas
    begin
      viagem_ids = ActiveRecord::Base.connection.select_values(
        "SELECT viagem_id FROM usuarios_viagens WHERE usuario_id = #{id} AND data_saida IS NULL"
      )
      Viagem.where(id: viagem_ids, status: ['planejada', 'em_andamento']).includes(:rota)
    rescue => e
      Rails.logger.error("Erro ao buscar minhas viagens ativas: #{e.message}")
      Viagem.none
    end
  end

  def minhas_viagens_concluidas
    begin
      viagem_ids = ActiveRecord::Base.connection.select_values(
        "SELECT viagem_id FROM usuarios_viagens WHERE usuario_id = #{id}"
      )
      Viagem.where(id: viagem_ids, status: 'concluida').includes(:rota)
    rescue => e
      Rails.logger.error("Erro ao buscar minhas viagens concluídas: #{e.message}")
      Viagem.none
    end
  end

  # Método para verificar se pode acessar uma viagem específica
  def pode_acessar_viagem?(viagem_id)
    begin
      result = ActiveRecord::Base.connection.select_value(
        "SELECT COUNT(*) FROM usuarios_viagens WHERE usuario_id = #{id} AND viagem_id = #{viagem_id}"
      )
      result.to_i > 0
    rescue => e
      Rails.logger.error("Erro ao verificar acesso à viagem: #{e.message}")
      false
    end
  end

  # Método para obter todas as viagens do usuário
  def viagens
    begin
      viagem_ids = ActiveRecord::Base.connection.select_values(
        "SELECT viagem_id FROM usuarios_viagens WHERE usuario_id = #{id}"
      )
      Viagem.where(id: viagem_ids)
    rescue => e
      Rails.logger.error("Erro ao buscar viagens: #{e.message}")
      Viagem.none
    end
  end
end
