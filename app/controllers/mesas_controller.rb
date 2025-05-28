class MesasController < ApplicationController
  before_action :authenticate_usuario!
  before_action :set_mesa, only: %i[ show edit update destroy ]

  # GET /mesas
  def index
    @mesas = Mesa.includes(:ponto).order(:numero_mesa)
    @mesas = @mesas.where(status: params[:status]) if params[:status].present?
    @mesas = @mesas.where(ponto_id: params[:ponto_id]) if params[:ponto_id].present?
    
    @pontos = Ponto.ativos

    render json: @mesas
  end

  # GET /mesas/1
  def show
    render json: @mesa
  end

  # GET /mesas/new
  def new
    @mesa = Mesa.new
    @pontos = Ponto.ativos
  end

  # GET /mesas/1/edit
  def edit
    @pontos = Ponto.ativos
  end

  # POST /mesas
  def create
    @mesa = Mesa.new(mesa_params)

    respond_to do |format|
      if @mesa.save
        format.html { redirect_to @mesa, notice: "Mesa foi criada com sucesso." }
        format.json { render :show, status: :created, location: @mesa }
      else
        @pontos = Ponto.ativos
        format.html { render :new, status: :unprocessable_entity }
        format.json { render json: @mesa.errors, status: :unprocessable_entity }
      end
    end
  end

  # PATCH/PUT /mesas/1
  def update
    respond_to do |format|
      if @mesa.update(mesa_params)
        format.html { redirect_to @mesa, notice: "Mesa foi atualizada com sucesso." }
        format.json { render :show, status: :ok, location: @mesa }
      else
        @pontos = Ponto.ativos
        format.html { render :edit, status: :unprocessable_entity }
        format.json { render json: @mesa.errors, status: :unprocessable_entity }
      end
    end
  end

  # DELETE /mesas/1
  def destroy
    @mesa.destroy!

    respond_to do |format|
      format.html { redirect_to mesas_path, status: :see_other, notice: "Mesa foi excluída com sucesso." }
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
      params.require(:mesa).permit(:numero_mesa, :localizacao, :status, :notas, :ponto_id)
    end
end
