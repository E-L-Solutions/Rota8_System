module Authorization
  extend ActiveSupport::Concern

  included do
    before_action :check_authorization, except: [:show, :index]
  end

  private

  def check_authorization
    unless current_usuario.admin?
      redirect_to funcionario_dashboard_path, alert: 'Acesso negado. Você não tem permissão para esta ação.'
    end
  end

  def admin_required
    unless current_usuario.admin?
      redirect_to funcionario_dashboard_path, alert: 'Acesso restrito para administradores.'
    end
  end

  def funcionario_or_admin
    unless current_usuario.admin? || current_usuario.employee? || current_usuario.driver?
      redirect_to root_path, alert: 'Acesso negado.'
    end
  end
end
