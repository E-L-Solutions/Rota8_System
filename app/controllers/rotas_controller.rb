class RotasController < ApplicationController
  before_action :authenticate_usuario!
  before_action :verificar_admin, except: [:show]
  before_action :set_rota, only: %i[ show edit update destroy ]

  def index
    @rotas = Rota.includes(:pontos).order(:nome_rota)
  end

  # Exemplo no controlador de Rotas (rotas_controller.rb)
def show
  @rota = Rota.find(params[:id])
  @pontos = @rota.pontos_rotas
  
  # Log para debug
  Rails.logger.info "Usuario #{current_usuario.email} (#{current_usuario.tipo_usuario}) acessando rota #{@rota.id}"
end


  def new
    @rota = Rota.new
  end

  def edit
  end

  def create
  @rota = Rota.new(rota_params)
  
  respond_to do |format|
    if @rota.save
      # Criar as associações com os pontos na sequência correta
      if params[:rota][:ponto_ids].present?
        params[:rota][:ponto_ids].each_with_index do |ponto_id, index|
          next if ponto_id.blank?
          @rota.pontos_rotas.create!(ponto_id: ponto_id, sequencia: index + 1)
        end
      end

      format.html { redirect_to rota_path(@rota), notice: "Rota foi criada com sucesso." }
      format.json { render :show, status: :created, location: @rota }
    else
      format.html { render :new, status: :unprocessable_entity }
      format.json { render json: @rota.errors, status: :unprocessable_entity }
    end
  end
end


  def update
  # Remover associações existentes
  @rota.pontos_rotas.destroy_all

  respond_to do |format|
    if @rota.update(rota_params)
      # Recriar as associações com os pontos na sequência correta
      if params[:rota][:pontos_ids].present?
        params[:rota][:pontos_ids].each_with_index do |ponto_id, index|
          next if ponto_id.blank?
          @rota.pontos_rotas.create!(ponto_id: ponto_id, sequencia: index + 1)
        end
      end

      format.html { redirect_to rota_path(@rota), notice: "Rota foi atualizada com sucesso." }
      format.json { render :show, status: :ok, location: @rota }
    else
      format.html { render :edit, status: :unprocessable_entity }
      format.json { render json: @rota.errors, status: :unprocessable_entity }
    end
  end
end


  def destroy
    @rota.destroy!

    respond_to do |format|
      format.html { redirect_to rotas_path, status: :see_other, notice: "Rota foi excluída com sucesso." }
      format.json { head :no_content }
    end
  end

  private

  def set_rota
    @rota = Rota.find(params[:id])
  end

 def rota_params
  params.require(:rota).permit(:nome_rota, ponto_ids: [])
end

  def verificar_admin
    unless current_usuario.admin?
      redirect_to funcionario_dashboard_path, alert: 'Acesso negado. Apenas administradores podem gerenciar rotas.'
    end
  end

end
