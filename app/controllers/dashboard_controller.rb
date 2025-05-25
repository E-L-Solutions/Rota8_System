class DashboardController < ApplicationController
  skip_before_action :authenticate_usuario!, only: [:index]
  # outras ações
end
