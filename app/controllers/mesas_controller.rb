class MesasController < ApplicationController
  before_action :authenticate_usuario!
  before_action :set_mesa, only: %i[ show edit update destroy ]

  # GET /mesas
  def index
    begin
      @mesas = Mesa.includes(:ponto).order(:numero_mesa)
      @mesas = @mesas.where(situacao: params[:status]) if params[:status].present?
      @mesas = @mesas.where(ponto_id: params[:ponto_id]) if params[:ponto_id].present?
      
      @pontos = Ponto.all || []
    rescue => e
      Rails.logger.error "Erro ao carregar mesas: #{e.message}"
      @mesas = []
      @pontos = []
      flash.now[:alert] = "Erro ao carregar dados das mesas."
    end
  end

  # GET /mesas/1
  def show
  end

  # GET /mesas/new
  def new
    unless current_usuario.admin?
      redirect_to "/mesas", alert: 'Acesso negado.'
      return
    end
    
    @mesa = Mesa.new
    @pontos = Ponto.all || []
  end

  # GET /mesas/1/edit
  def edit
    unless current_usuario.admin?
      redirect_to "/mesas", alert: 'Acesso negado.'
      return
    end
    
    @pontos = Ponto.all || []
  end

  # POST /mesas
  def create
    unless current_usuario.admin?
      redirect_to "/mesas", alert: 'Acesso negado.'
      return
    end

    @mesa = Mesa.new(mesa_params)

    respond_to do |format|
      if @mesa.save
        format.html { redirect_to "/mesas/#{@mesa.id}", notice: "Mesa foi criada com sucesso." }
        format.json { render :show, status: :created, location: @mesa }
      else
        @pontos = Ponto.all || []
        format.html { render :new, status: :unprocessable_entity }
        format.json { render json: @mesa.errors, status: :unprocessable_entity }
      end
    end
  end

  # PATCH/PUT /mesas/1
  def update
    unless current_usuario.admin?
      redirect_to "/mesas", alert: 'Acesso negado.'
      return
    end

    respond_to do |format|
      if @mesa.update(mesa_params)
        format.html { redirect_to "/mesas/#{@mesa.id}", notice: "Mesa foi atualizada com sucesso." }
        format.json { render :show, status: :ok, location: @mesa }
      else
        @pontos = Ponto.all || []
        format.html { render :edit, status: :unprocessable_entity }
        format.json { render json: @mesa.errors, status: :unprocessable_entity }
      end
    end
  end

  # DELETE /mesas/1
  def destroy
    unless current_usuario.admin?
      redirect_to "/mesas", alert: 'Acesso negado.'
      return
    end

    @mesa.destroy!

    respond_to do |format|
      format.html { redirect_to "/mesas", status: :see_other, notice: "Mesa foi excluída com sucesso." }
      format.json { head :no_content }
    end
  end

  private
    # Use callbacks to share common setup or constraints between actions.
    def set_mesa
      @mesa = Mesa.find(params[:id])
    end

    # Only allow a list of trusted parameters through.
    def mesa_params
      params.require(:mesa).permit(:numero_mesa, :localizacao, :situacao, :notas, :ponto_id, :status)
    end
end
