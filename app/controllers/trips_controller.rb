# app/controllers/trips_controller.rb
class TripsController < ApplicationController
  before_action :set_trip, only: [:show, :edit, :update, :destroy]

  def index
    # Dados de exemplo para as viagens
    @trips = [
      {
        id: 1,
        route: "Zona Sul - Segunda",
        employee: "Carlos Silva",
        vehicle: "Fiat Strada - ABC-1234",
        start_date: "10/04/2023 08:15",
        end_date: "10/04/2023 17:30",
        status: "completed",
        points_visited: 12,
        total_collected: 5840,
      },
      {
        id: 2,
        route: "Centro - Terça",
        employee: "Carlos Silva",
        vehicle: "Fiat Strada - ABC-1234",
        start_date: "11/04/2023 08:00",
        end_date: "11/04/2023 16:45",
        status: "completed",
        points_visited: 15,
        total_collected: 7250,
      },
      {
        id: 3,
        route: "Zona Leste - Quarta",
        employee: "Ana Oliveira",
        vehicle: "VW Saveiro - DEF-5678",
        start_date: "12/04/2023 08:30",
        end_date: "12/04/2023 18:00",
        status: "completed",
        points_visited: 18,
        total_collected: 8120,
      },
      {
        id: 4,
        route: "Zona Norte - Quinta",
        employee: "João Santos",
        vehicle: "VW Saveiro - DEF-5678",
        start_date: "13/04/2023 08:00",
        end_date: nil,
        status: "in_progress",
        points_visited: 8,
        total_collected: 3600,
      },
      {
        id: 5,
        route: "Zona Oeste - Sexta",
        employee: "Carlos Silva",
        vehicle: "Fiat Strada - ABC-1234",
        start_date: "14/04/2023 08:15",
        end_date: "14/04/2023 17:00",
        status: "completed",
        points_visited: 10,
        total_collected: 4950,
      },
    ]
  end

  def show
    # Exibir detalhes de uma viagem específica
  end

  def new
    # Formulário para criar uma nova viagem
  end

  def edit
    # Formulário para editar uma viagem existente
  end

  def create
    # Criar uma nova viagem
    redirect_to trips_path, notice: 'Viagem criada com sucesso.'
  end

  def update
    # Atualizar uma viagem existente
    redirect_to trips_path, notice: 'Viagem atualizada com sucesso.'
  end

  def destroy
    # Excluir uma viagem
    redirect_to trips_path, notice: 'Viagem excluída com sucesso.'
  end

  private

  def set_trip
    # Em um aplicativo real, você buscaria a viagem no banco de dados
    # Para este exemplo, vamos apenas simular
    @trip = {
      id: params[:id].to_i,
      route: "Viagem #{params[:id]}",
      employee: "Funcionário de Exemplo",
      vehicle: "Veículo de Exemplo",
      start_date: "01/01/2023 08:00",
      end_date: nil,
      status: "in_progress",
      points_visited: 0,
      total_collected: 0,
    }
  end

  def trip_params
    params.require(:trip).permit(:route, :employee, :vehicle, :start_date, :end_date, :status)
  end
end