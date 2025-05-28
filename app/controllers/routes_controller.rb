class RoutesController < ApplicationController
  before_action :authenticate_usuario!
  before_action :set_rota, only: [:show, :edit, :update, :destroy]

  def index
    @rotas = Rota.includes(:pontos, :viagens).order(:nome_rota)
    @rotas = @rotas.where("nome_rota ILIKE ?", "%#{params[:search]}%") if params[:search].present?
  end

  def show
    @pontos = @rota.pontos_ordenados
    @viagens_recentes = @rota.viagens.includes(:usuarios).order(data_inicio: :desc).limit(5)
  end

  def new
    @rota = Rota.new
  end

  def create
    @rota = Rota.new(rota_params)
    
    if @rota.save
      redirect_to routes_path, notice: 'Rota criada com sucesso.'
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @rota.update(rota_params)
      redirect_to @rota, notice: 'Rota atualizada com sucesso.'
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @rota.destroy
    redirect_to routes_path, notice: 'Rota excluída com sucesso.'
  end

  private

  def set_rota
    @rota = Rota.find(params[:id])
  end

  def rota_params
    params.require(:rota).permit(:nome_rota)
  end
end
