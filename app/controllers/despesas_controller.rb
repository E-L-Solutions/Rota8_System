class DespesasController < ApplicationController
  before_action :authenticate_usuario!
  before_action :set_despesa, only: %i[ show edit update destroy ]

  # GET /despesas or /despesas.json
  def index
    @despesas = Despesa.includes(:viagem).order(data_despesa: :desc)
  end

  # GET /despesas/1 or /despesas/1.json
  def show
  end

  # GET /despesas/new
  def new
    @despesa = Despesa.new
    @viagens = Viagem.ativas
  end

  # GET /despesas/1/edit
  def edit
    @viagens = Viagem.ativas
  end

  # POST /despesas or /despesas.json
  def create
    @despesa = Despesa.new(despesa_params)

    respond_to do |format|
      if @despesa.save
        format.html { redirect_to @despesa, notice: "Despesa foi criada com sucesso." }
        format.json { render :show, status: :created, location: @despesa }
      else
        @viagens = Viagem.ativas
        format.html { render :new, status: :unprocessable_entity }
        format.json { render json: @despesa.errors, status: :unprocessable_entity }
      end
    end
  end

  # PATCH/PUT /despesas/1 or /despesas/1.json
  def update
    respond_to do |format|
      if @despesa.update(despesa_params)
        format.html { redirect_to @despesa, notice: "Despesa foi atualizada com sucesso." }
        format.json { render :show, status: :ok, location: @despesa }
      else
        @viagens = Viagem.ativas
        format.html { render :edit, status: :unprocessable_entity }
        format.json { render json: @despesa.errors, status: :unprocessable_entity }
      end
    end
  end

  # DELETE /despesas/1 or /despesas/1.json
  def destroy
    @despesa.destroy!

    respond_to do |format|
      format.html { redirect_to despesas_path, status: :see_other, notice: "Despesa foi excluída com sucesso." }
      format.json { head :no_content }
    end
  end

  private
    # Use callbacks to share common setup or constraints between actions.
    def set_despesa
      @despesa = Despesa.find(params[:id])
    end

    # Only allow a list of trusted parameters through.
    def despesa_params
      params.require(:despesa).permit(:tipo, :valor, :data_despesa, :notas, :viagem_id)
    end
end
