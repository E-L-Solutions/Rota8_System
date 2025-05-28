# app/controllers/trips_controller.rb
class TripsController < ApplicationController
  before_action :authenticate_usuario!
  before_action :set_viagem, only: [:show, :edit, :update, :destroy]

  def index
    @viagens = Viagem.includes(:rota, :usuarios, :checkins, :despesas)
                    .order(data_inicio: :desc)
    
    @viagens = @viagens.joins(:rota).where("rotas.nome_rota ILIKE ?", "%#{params[:search]}%") if params[:search].present?
    @viagens = @viagens.where(status: params[:status]) if params[:status].present?
  end

  def show
    @checkins = @viagem.checkins.includes(:ponto).order(:created_at)
    @despesas = @viagem.despesas.order(:data_despesa)
    @ocorrencias = @viagem.ocorrencias.order(:hora_ocorrencia)
  end

  def new
    @viagem = Viagem.new
    @rotas = Rota.all
    @usuarios = Usuario.where(status: 'ativo')
  end

  def create
    @viagem = Viagem.new(viagem_params)
    
    if @viagem.save
      # Adicionar usuários à viagem se especificados
      if params[:usuario_ids].present?
        params[:usuario_ids].each do |usuario_id|
          @viagem.usuarios_viagens.create(
            usuario_id: usuario_id,
            papel: 'operador',
            data_entrada: @viagem.data_inicio
          )
        end
      end
      
      redirect_to @viagem, notice: 'Viagem criada com sucesso.'
    else
      @rotas = Rota.all
      @usuarios = Usuario.where(status: 'ativo')
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    @rotas = Rota.all
    @usuarios = Usuario.where(status: 'ativo')
  end

  def update
    if @viagem.update(viagem_params)
      redirect_to @viagem, notice: 'Viagem atualizada com sucesso.'
    else
      @rotas = Rota.all
      @usuarios = Usuario.where(status: 'ativo')
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @viagem.destroy
    redirect_to trips_path, notice: 'Viagem excluída com sucesso.'
  end

  private

  def set_viagem
    @viagem = Viagem.find(params[:id])
  end

  def viagem_params
    params.require(:viagem).permit(:rota_id, :data_inicio, :status)
  end
end
