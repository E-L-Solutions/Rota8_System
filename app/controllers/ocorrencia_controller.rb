class OcorrenciaController < ApplicationController
  before_action :authenticate_usuario!
  before_action :set_ocorrencia, only: [:show, :edit, :update, :destroy]

  # GET /ocorrencia
  # GET /ocorrencia.json
  def index
    @ocorrencias = Ocorrencia.includes(:viagem).order(hora_ocorrencia: :desc)
  end

  # GET /ocorrencia/1
  # GET /ocorrencia/1.json
  def show
  end

  # GET /ocorrencia/new
  def new
    @ocorrencia = Ocorrencia.new
    @viagens = Viagem.ativas
  end

  # GET /ocorrencia/1/edit
  def edit
    @viagens = Viagem.ativas
  end

  # POST /ocorrencia
  # POST /ocorrencia.json
  def create
    @ocorrencia = Ocorrencia.new(ocorrencia_params)

    respond_to do |format|
      if @ocorrencia.save
        format.html { redirect_to @ocorrencia, notice: "Ocorrência foi criada com sucesso." }
        format.json { render :show, status: :created, location: @ocorrencia }
      else
        @viagens = Viagem.ativas
        format.html { render :new }
        format.json { render json: @ocorrencia.errors, status: :unprocessable_entity }
      end
    end
  end

  # PATCH/PUT /ocorrencia/1
  # PATCH/PUT /ocorrencia/1.json
  def update
    respond_to do |format|
      if @ocorrencia.update(ocorrencia_params)
        format.html { redirect_to @ocorrencia, notice: "Ocorrência foi atualizada com sucesso." }
        format.json { render :show, status: :ok, location: @ocorrencia }
      else
        @viagens = Viagem.ativas
        format.html { render :edit }
        format.json { render json: @ocorrencia.errors, status: :unprocessable_entity }
      end
    end
  end

  # DELETE /ocorrencia/1
  # DELETE /ocorrencia/1.json
  def destroy
    @ocorrencia.destroy!

    respond_to do |format|
      format.html { redirect_to ocorrencia_index_path, status: :see_other, notice: "Ocorrência foi excluída com sucesso." }
      format.json { head :no_content }
    end
  end

  private
    # Use callbacks to share common setup or constraints between actions.
    def set_ocorrencia
      @ocorrencia = Ocorrencia.find(params[:id])
    end

    # Never trust parameters from the scary internet, only allow the white list through.
    def ocorrencia_params
      params.require(:ocorrencia).permit(:tipo, :hora_ocorrencia, :descricao, :caminho_anexo, :viagem_id)
    end
end
