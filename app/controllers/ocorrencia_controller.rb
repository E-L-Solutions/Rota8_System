class OcorrenciasController < ApplicationController
  before_action :authenticate_usuario!
  before_action :set_ocorrencia, only: %i[ show edit update destroy ]

  def index
    @ocorrencias = Ocorrencia.includes(:viagem).order(hora_ocorrencia: :desc)
  end

  def show
  end

  def new
    @ocorrencia = Ocorrencia.new
    @viagens = Viagem.ativas
  end

  def edit
    @viagens = Viagem.ativas
  end

  def create
    @ocorrencia = Ocorrencia.new(ocorrencia_params)
    @ocorrencia.hora_ocorrencia = Time.current if @ocorrencia.hora_ocorrencia.blank?

    respond_to do |format|
      if @ocorrencia.save
        format.html { redirect_to @ocorrencia, notice: "Ocorrência foi criada com sucesso." }
        format.json { render :show, status: :created, location: @ocorrencia }
      else
        @viagens = Viagem.ativas
        format.html { render :new, status: :unprocessable_entity }
        format.json { render json: @ocorrencia.errors, status: :unprocessable_entity }
      end
    end
  end

  def update
    respond_to do |format|
      if @ocorrencia.update(ocorrencia_params)
        format.html { redirect_to @ocorrencia, notice: "Ocorrência foi atualizada com sucesso." }
        format.json { render :show, status: :ok, location: @ocorrencia }
      else
        @viagens = Viagem.ativas
        format.html { render :edit, status: :unprocessable_entity }
        format.json { render json: @ocorrencia.errors, status: :unprocessable_entity }
      end
    end
  end

  def destroy
    @ocorrencia.destroy!

    respond_to do |format|
      format.html { redirect_to ocorrencias_path, status: :see_other, notice: "Ocorrência foi excluída com sucesso." }
      format.json { head :no_content }
    end
  end

  private

  def set_ocorrencia
    @ocorrencia = Ocorrencia.find(params.expect(:id))
  end

  def ocorrencia_params
    params.expect(ocorrencia: [ :viagem_id, :tipo, :hora_ocorrencia, :descricao, :caminho_anexo ])
  end
end
