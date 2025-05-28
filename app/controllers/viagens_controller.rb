class ViagensController < ApplicationController
  before_action :authenticate_usuario!
  before_action :set_viagem, only: %i[ show edit update destroy ]

  def index
    @viagens = Viagem.includes(:rota, :usuarios).order(data_inicio: :desc)
  end

  def show
  end

  def new
    @viagem = Viagem.new
    @rotas = Rota.all
  end

  def edit
    @rotas = Rota.all
  end

  def create
    @viagem = Viagem.new(viagem_params)

    respond_to do |format|
      if @viagem.save
        format.html { redirect_to @viagem, notice: "Viagem foi criada com sucesso." }
        format.json { render :show, status: :created, location: @viagem }
      else
        @rotas = Rota.all
        format.html { render :new, status: :unprocessable_entity }
        format.json { render json: @viagem.errors, status: :unprocessable_entity }
      end
    end
  end

  def update
    respond_to do |format|
      if @viagem.update(viagem_params)
        format.html { redirect_to @viagem, notice: "Viagem foi atualizada com sucesso." }
        format.json { render :show, status: :ok, location: @viagem }
      else
        @rotas = Rota.all
        format.html { render :edit, status: :unprocessable_entity }
        format.json { render json: @viagem.errors, status: :unprocessable_entity }
      end
    end
  end

  def destroy
    @viagem.destroy!

    respond_to do |format|
      format.html { redirect_to viagens_path, status: :see_other, notice: "Viagem foi excluída com sucesso." }
      format.json { head :no_content }
    end
  end

  private

  def set_viagem
    @viagem = Viagem.find(params.expect(:id))
  end

  def viagem_params
    params.expect(viagem: [ :rota_id, :data_inicio, :status ])
  end
end
