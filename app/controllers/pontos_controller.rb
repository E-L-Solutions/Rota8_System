class PontosController < ApplicationController
  include Authorization
  before_action :admin_required
  before_action :set_ponto, only: [:show, :edit, :update, :destroy]
  
  def index
    @pontos = Ponto.includes(:mesas)
                   .order(:nome_cliente)
    
    @pontos = @pontos.where("nome_cliente ILIKE ?", "%#{params[:search]}%") if params[:search].present?
    # @pontos = @pontos.where(status: params[:status]) if params[:status].present?
  end
  
  def show
    # @mesas = @ponto.mesas.order(:numero_mesa)
  end
  
  def new
    @ponto = Ponto.new
  end
  
  def create
    @ponto = Ponto.new(ponto_params)
    
    if @ponto.save
      redirect_to @ponto, notice: 'Ponto criado com sucesso.'
    else
      render :new, status: :unprocessable_entity
    end
  end
  
  def edit
  end
  
  def update
    if @ponto.update(ponto_params)
      redirect_to @ponto, notice: 'Ponto atualizado com sucesso.'
    else
      render :edit, status: :unprocessable_entity
    end
  end
  
  def destroy
    @ponto.destroy
    redirect_to pontos_path, notice: 'Ponto removido com sucesso.'
  end
  
  private
  
  def set_ponto
    @ponto = Ponto.find(params[:id])
  end
  
  def ponto_params
    params.require(:ponto).permit(:nome_cliente, :cpf_cnpj, :endereco, :telefone, 
                                  :quantia_esperada, :status, :notas, :latitude, :longitude)
  end
end
