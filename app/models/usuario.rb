class Usuario < ApplicationRecord
  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable, :trackable and :omniauthable
 devise :database_authenticatable, :registerable, :recoverable, :rememberable, :validatable
  has_many :usuarios_viagens, foreign_key: :usuario_id
  has_many :viagens, through: :usuarios_viagens
end
