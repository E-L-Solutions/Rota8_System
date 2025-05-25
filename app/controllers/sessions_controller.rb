class Usuarios::SessionsController < Devise::SessionsController
  def new
    self.resource = resource_class.new(sign_in_params)
    @resource = resource
    @devise_mapping = devise_mapping
    super
  end
end
