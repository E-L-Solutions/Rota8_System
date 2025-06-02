class Usuario < ApplicationRecord
 # Devise
 devise :database_authenticatable, :registerable, :recoverable, :rememberable, :validatable

 # Relacionamentos - comentados temporariamente para resolver o erro
 # has_many :usuario_viagens, class_name: "UsuarioViagem", foreign_key: :usuario_id, dependent: :destroy
 # has_many :viagens, through: :usuario_viagens

 # Validações
 validates :nome, presence: true
 validates :tipo_usuario, presence: true
 validates :status, presence: true

 # Enums para melhor controle (usando a sintaxe correta do Rails)
 enum :tipo_usuario, {
   admin: 'admin',
   employee: 'employee', 
   driver: 'driver',
   operador: 'operador'
 }

 enum :status, {
   active: 'active',
   inactive: 'inactive',
   ativo: 'ativo',
   inativo: 'inativo'
 }

 # Métodos auxiliares para verificação de tipo
 def admin?
   tipo_usuario == 'admin'
 end

 def funcionario?
   employee? || driver? || operador?
 end

 def pode_acessar_admin?
   admin?
 end

 def pode_acessar_funcionario?
   funcionario?
 end
end
