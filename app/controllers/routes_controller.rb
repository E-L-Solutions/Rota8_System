# app/controllers/routes_controller.rb
class RoutesController < ApplicationController
  before_action :set_route, only: [:show, :edit, :update, :destroy]

  def index
    # Dados de exemplo para as rotas
    @routes = [
      {
        id: 1,
        name: "Zona Sul - Segunda",
        region: "Zona Sul",
        point_count: 12,
        status: "active",
      },
      {
        id: 2,
        name: "Centro - Terça",
        region: "Centro",
        point_count: 15,
        status: "active",
      },
      {
        id: 3,
        name: "Zona Leste - Quarta",
        region: "Zona Leste",
        point_count: 18,
        status: "active",
      },
      {
        id: 4,
        name: "Zona Norte - Quinta",
        region: "Zona Norte",
        point_count: 14,
        status: "inactive",
      },
      {
        id: 5,
        name: "Zona Oeste - Sexta",
        region: "Zona Oeste",
        point_count: 10,
        status: "active",
      },
    ]
  end

  def show
    # Exibir detalhes de uma rota específica
  end

  def new
    # Formulário para criar uma nova rota
  end

  def edit
    # Formulário para editar uma rota existente
  end

  def create
    # Criar uma nova rota
    redirect_to routes_path, notice: 'Rota criada com sucesso.'
  end

  def update
    # Atualizar uma rota existente
    redirect_to routes_path, notice: 'Rota atualizada com sucesso.'
  end

  def destroy
    # Excluir uma rota
    redirect_to routes_path, notice: 'Rota excluída com sucesso.'
  end

  private

  def set_route
    # Em um aplicativo real, você buscaria a rota no banco de dados
    # Para este exemplo, vamos apenas simular
    @route = {
      id: params[:id].to_i,
      name: "Rota #{params[:id]}",
      region: "Região de Exemplo",
      point_count: 10,
      status: "active",
    }
  end

  def route_params
    params.require(:route).permit(:name, :region, :status)
  end
end