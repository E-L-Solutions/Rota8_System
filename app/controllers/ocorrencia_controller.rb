class OcorrenciaController < ApplicationController
  before_action :set_ocorrencium, only: %i[ show edit update destroy ]

  # GET /ocorrencia or /ocorrencia.json
  def index
    @ocorrencia = Ocorrencium.all
  end

  # GET /ocorrencia/1 or /ocorrencia/1.json
  def show
  end

  # GET /ocorrencia/new
  def new
    @ocorrencium = Ocorrencium.new
  end

  # GET /ocorrencia/1/edit
  def edit
  end

  # POST /ocorrencia or /ocorrencia.json
  def create
    @ocorrencium = Ocorrencium.new(ocorrencium_params)

    respond_to do |format|
      if @ocorrencium.save
        format.html { redirect_to @ocorrencium, notice: "Ocorrencium was successfully created." }
        format.json { render :show, status: :created, location: @ocorrencium }
      else
        format.html { render :new, status: :unprocessable_entity }
        format.json { render json: @ocorrencium.errors, status: :unprocessable_entity }
      end
    end
  end

  # PATCH/PUT /ocorrencia/1 or /ocorrencia/1.json
  def update
    respond_to do |format|
      if @ocorrencium.update(ocorrencium_params)
        format.html { redirect_to @ocorrencium, notice: "Ocorrencium was successfully updated." }
        format.json { render :show, status: :ok, location: @ocorrencium }
      else
        format.html { render :edit, status: :unprocessable_entity }
        format.json { render json: @ocorrencium.errors, status: :unprocessable_entity }
      end
    end
  end

  # DELETE /ocorrencia/1 or /ocorrencia/1.json
  def destroy
    @ocorrencium.destroy!

    respond_to do |format|
      format.html { redirect_to ocorrencia_path, status: :see_other, notice: "Ocorrencium was successfully destroyed." }
      format.json { head :no_content }
    end
  end

  private
    # Use callbacks to share common setup or constraints between actions.
    def set_ocorrencium
      @ocorrencium = Ocorrencium.find(params.expect(:id))
    end

    # Only allow a list of trusted parameters through.
    def ocorrencium_params
      params.expect(ocorrencium: [ :descricao, :caminho_anexo, :data, :ponto_id, :usuario_id ])
    end
end
