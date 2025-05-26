class DashboardController < ApplicationController
  before_action :authenticate_usuario!

  def index
    # opcional: redirecionar se usuário não for admin
  end
end
