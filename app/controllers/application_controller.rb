class ApplicationController < ActionController::Base
  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern
  
  before_action :authenticate_usuario!
  before_action :configure_permitted_parameters, if: :devise_controller?
  
  protect_from_forgery with: :exception
  
  private
  
  def configure_permitted_parameters
    devise_parameter_sanitizer.permit(:sign_up, keys: [:nome, :email, :telefone, :cargo])
    devise_parameter_sanitizer.permit(:account_update, keys: [:nome, :email, :telefone, :cargo])
  end

  def after_sign_in_path_for(resource)
    if resource.admin?
      dashboard_path
    else
      funcionario_dashboard_path
    end
  end
end
