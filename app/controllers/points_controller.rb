# app/controllers/points_controller.rb
class PointsController < ApplicationController
  before_action :set_table, only: [:show, :edit, :update, :destroy]

  def index
    # Dados de exemplo para as mesas
    @tables = [
      {
        id: 1,
        name: "Mesa 1",
        location: "Bar do João",
        address: "Rua das Flores, 123 - Centro, São Paulo - SP",
        phone: "(11) 98765-4321",
        expected_value: 500,
        status: "active",
        observations: "Mesa em ótimo estado",
        type: "Profissional",
        last_maintenance: "10/03/2023",
      },
      {
        id: 2,
        name: "Mesa 2",
        location: "Lanchonete da Maria",
        address: "Av. Paulista, 1000 - Bela Vista, São Paulo - SP",
        phone: "(11) 91234-5678",
        expected_value: 350,
        status: "active",
        observations: "Precisa trocar o feltro em breve",
        type: "Semi-profissional",
        last_maintenance: "15/02/2023",
      },
      {
        id: 3,
        name: "Mesa 3",
        location: "Padaria Santo Antônio",
        address: "Rua Augusta, 500 - Consolação, São Paulo - SP",
        phone: "(11) 97777-8888",
        expected_value: 450,
        status: "inactive",
        observations: "Em manutenção - troca de feltro",
        type: "Profissional",
        last_maintenance: "05/04/2023",
      },
      {
        id: 4,
        name: "Mesa 4",
        location: "Restaurante Sabor & Arte",
        address: "Rua Oscar Freire, 200 - Jardins, São Paulo - SP",
        phone: "(11) 96666-7777",
        expected_value: 600,
        status: "active",
        observations: "Mesa nova, instalada recentemente",
        type: "Profissional",
        last_maintenance: "01/04/2023",
      },
      {
        id: 5,
        name: "Mesa 5",
        location: "Pizzaria Bella Napoli",
        address: "Rua Avanhandava, 50 - Centro, São Paulo - SP",
        phone: "(11) 95555-4444",
        expected_value: 550,
        status: "active",
        observations: "Tacos precisam ser substituídos",
        type: "Semi-profissional",
        last_maintenance: "20/03/2023",
      },
    ]
  end

  def show
    # Exibir detalhes de uma mesa específica
  end

  def new
    # Formulário para criar uma nova mesa
  end

  def edit
    # Formulário para editar uma mesa existente
  end

  def create
    # Criar uma nova mesa
    redirect_to points_path, notice: 'Mesa criada com sucesso.'
  end

  def update
    # Atualizar uma mesa existente
    redirect_to points_path, notice: 'Mesa atualizada com sucesso.'
  end

  def destroy
    # Excluir uma mesa
    redirect_to points_path, notice: 'Mesa excluída com sucesso.'
  end

  private

  def set_table
    # Em um aplicativo real, você buscaria a mesa no banco de dados
    # Para este exemplo, vamos apenas simular
    @table = {
      id: params[:id].to_i,
      name: "Mesa #{params[:id]}",
      location: "Local de Exemplo",
      address: "Endereço de Exemplo",
      phone: "(11) 99999-9999",
      expected_value: 500,
      status: "active",
      observations: "Observações de exemplo",
      type: "Profissional",
      last_maintenance: "01/01/2023",
    }
  end

  def table_params
    params.require(:table).permit(:name, :location, :address, :phone, :expected_value, :status, :observations, :type)
  end
end