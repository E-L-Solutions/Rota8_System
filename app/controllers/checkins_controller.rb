class CheckinsController < ApplicationController
  before_action :authenticate_usuario!
  before_action :set_checkin, only: %i[ show edit update destroy ]

  def index
    @checkins = Checkin.includes(:viagem, :ponto).order(hora_checkin: :desc)
    @checkins = @checkins.where(status: params[:status]) if params[:status].present?
    @checkins = @checkins.joins(:ponto).where("pontos.nome_cliente ILIKE ?", "%#{params[:search]}%") if params[:search].present?
  end

  def show
  end

  def new
    @checkin = Checkin.new
    @viagens = Viagem.ativas
    @pontos = Ponto.ativos
  end

  def edit
    @viagens = Viagem.ativas
    @pontos = Ponto.ativos
  end

  def create
    @checkin = Checkin.new(checkin_params)
    @checkin.hora_checkin = Time.current if @checkin.hora_checkin.blank?

    respond_to do |format|
      if @checkin.save
        format.html { redirect_to @checkin, notice: "Check-in foi criado com sucesso." }
        format.json { render :show, status: :created, location: @checkin }
      else
        @viagens = Viagem.ativas
        @pontos = Ponto.ativos
        format.html { render :new, status: :unprocessable_entity }
        format.json { render json: @checkin.errors, status: :unprocessable_entity }
      end
    end
  end

  def update
    respond_to do |format|
      if @checkin.update(checkin_params)
        format.html { redirect_to @checkin, notice: "Check-in foi atualizado com sucesso." }
        format.json { render :show, status: :ok, location: @checkin }
      else
        @viagens = Viagem.ativas
        @pontos = Ponto.ativos
        format.html { render :edit, status: :unprocessable_entity }
        format.json { render json: @checkin.errors, status: :unprocessable_entity }
      end
    end
  end

  def destroy
    @checkin.destroy!

    respond_to do |format|
      format.html { redirect_to checkins_path, status: :see_other, notice: "Check-in foi excluído com sucesso." }
      format.json { head :no_content }
    end
  end

  private

  def set_checkin
    @checkin = Checkin.find(params.expect(:id))
  end

  def checkin_params
    params.expect(checkin: [ :hora_checkin, :hora_checkout, :quantia_coletada, :forma_pagamento, :notas, :caminho_recibo, :status, :ponto_id, :viagem_id ])
  end
end
