class FuncionarioController < ApplicationController
  before_action :authenticate_usuario!
  before_action :funcionario_required

  def dashboard
    @usuario = current_usuario
    @viagens_ativas = viagens_do_funcionario.where(status: ['planejada', 'em_andamento'])
    @viagem_atual = @viagens_ativas.first
    
    if @viagem_atual
      @checkins_pendentes = checkins_pendentes_da_viagem(@viagem_atual)
      @checkins_realizados = checkins_realizados_da_viagem(@viagem_atual)
      @despesas_viagem = despesas_da_viagem(@viagem_atual)
      @ocorrencias_viagem = ocorrencias_da_viagem(@viagem_atual)
    end

    @estatisticas = calcular_estatisticas_funcionario
  rescue => e
    Rails.logger.error "Erro no dashboard do funcionário: #{e.message}"
    @usuario = current_usuario
    @viagens_ativas = []
    @viagem_atual = nil
    @checkins_pendentes = []
    @checkins_realizados = []
    @despesas_viagem = []
    @ocorrencias_viagem = []
    @estatisticas = { checkins_hoje: 0, viagens_concluidas: 0, total_coletado_mes: 0, ocorrencias_mes: 0 }
  end

  def checkin
    @checkin = Checkin.new
    @viagem = find_viagem_for_checkin
    
    if @viagem
      @pontos = pontos_da_rota(@viagem)
    else
      redirect_to funcionario_dashboard_path, alert: 'Nenhuma viagem ativa encontrada para fazer check-in.'
    end
  rescue => e
    Rails.logger.error "Erro ao carregar checkin: #{e.message}"
    redirect_to funcionario_dashboard_path, alert: 'Erro ao carregar página de check-in.'
  end

  def create_checkin
    @viagem = find_viagem_for_checkin
    
    if @viagem
      @checkin = @viagem.checkins.build(checkin_params)
      @checkin.hora_checkin = Time.current
      @checkin.status = 'pendente'

      if @checkin.save
        redirect_to funcionario_dashboard_path, notice: 'Check-in realizado com sucesso!'
      else
        @pontos = pontos_da_rota(@viagem)
        render :checkin, status: :unprocessable_entity
      end
    else
      redirect_to funcionario_dashboard_path, alert: 'Nenhuma viagem ativa encontrada.'
    end
  rescue => e
    Rails.logger.error "Erro ao criar checkin: #{e.message}"
    redirect_to funcionario_dashboard_path, alert: 'Erro ao realizar check-in.'
  end

  def checkout
    @viagem = viagens_do_funcionario.find_by(id: params[:viagem_id])
    @checkin = @viagem&.checkins&.find_by(id: params[:id])
    
    if @checkin
      @checkin.update(hora_checkout: Time.current, status: 'concluido')
      redirect_to funcionario_dashboard_path, notice: 'Check-out realizado com sucesso!'
    else
      redirect_to funcionario_dashboard_path, alert: 'Check-in não encontrado.'
    end
  rescue => e
    Rails.logger.error "Erro ao fazer checkout: #{e.message}"
    redirect_to funcionario_dashboard_path, alert: 'Erro ao realizar check-out.'
  end

  def nova_ocorrencia
    @ocorrencia = Ocorrencia.new
    @viagem = find_viagem_for_ocorrencia
    
    unless @viagem
      redirect_to funcionario_dashboard_path, alert: 'Nenhuma viagem ativa encontrada para registrar ocorrência.'
    end
  rescue => e
    Rails.logger.error "Erro ao carregar nova ocorrência: #{e.message}"
    redirect_to funcionario_dashboard_path, alert: 'Erro ao carregar página de ocorrência.'
  end

  def create_ocorrencia
    @viagem = find_viagem_for_ocorrencia
    
    if @viagem
      @ocorrencia = @viagem.ocorrencias.build(ocorrencia_params)
      @ocorrencia.hora_ocorrencia = Time.current

      if @ocorrencia.save
        redirect_to funcionario_dashboard_path, notice: 'Ocorrência registrada com sucesso!'
      else
        render :nova_ocorrencia, status: :unprocessable_entity
      end
    else
      redirect_to funcionario_dashboard_path, alert: 'Nenhuma viagem ativa encontrada.'
    end
  rescue => e
    Rails.logger.error "Erro ao criar ocorrência: #{e.message}"
    redirect_to funcionario_dashboard_path, alert: 'Erro ao registrar ocorrência.'
  end

  def nova_despesa
    @despesa = Despesa.new
    @viagem = find_viagem_for_despesa
    
    unless @viagem
      redirect_to funcionario_dashboard_path, alert: 'Nenhuma viagem ativa encontrada para registrar despesa.'
    end
  rescue => e
    Rails.logger.error "Erro ao carregar nova despesa: #{e.message}"
    redirect_to funcionario_dashboard_path, alert: 'Erro ao carregar página de despesa.'
  end

  def create_despesa
    @viagem = find_viagem_for_despesa
    
    if @viagem
      @despesa = @viagem.despesas.build(despesa_params)
      @despesa.data_despesa = Date.current unless @despesa.data_despesa

      if @despesa.save
        redirect_to funcionario_dashboard_path, notice: 'Despesa registrada com sucesso!'
      else
        render :nova_despesa, status: :unprocessable_entity
      end
    else
      redirect_to funcionario_dashboard_path, alert: 'Nenhuma viagem ativa encontrada.'
    end
  rescue => e
    Rails.logger.error "Erro ao criar despesa: #{e.message}"
    redirect_to funcionario_dashboard_path, alert: 'Erro ao registrar despesa.'
  end

  private

  def funcionario_required
    unless current_usuario && (current_usuario.tipo_usuario == 'employee' || 
                              current_usuario.tipo_usuario == 'driver' || 
                              current_usuario.tipo_usuario == 'operador')
      redirect_to dashboard_path, alert: 'Acesso restrito para funcionários.'
    end
  end

  def viagens_do_funcionario
    # Como não há relação direta usuário-viagem no schema atual,
    # vamos assumir que funcionários podem acessar viagens ativas
    # Você pode ajustar esta lógica conforme sua regra de negócio
    Viagem.where(status: ['planejada', 'em_andamento'])
  end

  def find_viagem_for_checkin
    if params[:viagem_id].present?
      viagens_do_funcionario.find_by(id: params[:viagem_id])
    else
      viagens_do_funcionario.first
    end
  end

  def find_viagem_for_ocorrencia
    if params[:viagem_id].present?
      viagens_do_funcionario.find_by(id: params[:viagem_id])
    else
      viagens_do_funcionario.first
    end
  end

  def find_viagem_for_despesa
    if params[:viagem_id].present?
      viagens_do_funcionario.find_by(id: params[:viagem_id])
    else
      viagens_do_funcionario.first
    end
  end

  def pontos_da_rota(viagem)
    if viagem&.rota&.pontos&.any?
      viagem.rota.pontos
    else
      Ponto.all
    end
  end

  def checkins_pendentes_da_viagem(viagem)
    viagem.checkins.where(status: ['pendente', nil])
  end

  def checkins_realizados_da_viagem(viagem)
    viagem.checkins.where(status: 'concluido').order(hora_checkin: :desc).limit(5)
  end

  def despesas_da_viagem(viagem)
    viagem.despesas.order(created_at: :desc).limit(5)
  end

  def ocorrencias_da_viagem(viagem)
    viagem.ocorrencias.order(created_at: :desc).limit(5)
  end

  def calcular_estatisticas_funcionario
    viagens_ids = viagens_do_funcionario.ids
    
    {
      checkins_hoje: Checkin.where(viagem_id: viagens_ids)
                           .where(hora_checkin: Date.current.all_day).count,
      viagens_concluidas: Viagem.where(status: 'concluida').count,
      total_coletado_mes: calcular_total_coletado_mes,
      ocorrencias_mes: Ocorrencia.where(viagem_id: viagens_ids)
                                 .where(created_at: Date.current.beginning_of_month..Date.current.end_of_month).count
    }
  rescue => e
    Rails.logger.error "Erro ao calcular estatísticas: #{e.message}"
    { checkins_hoje: 0, viagens_concluidas: 0, total_coletado_mes: 0, ocorrencias_mes: 0 }
  end

  def calcular_total_coletado_mes
    viagens_ids = viagens_do_funcionario.ids
    
    Checkin.where(viagem_id: viagens_ids)
           .where(hora_checkin: Date.current.beginning_of_month..Date.current.end_of_month)
           .sum(:quantia_coletada) || 0
  rescue
    0
  end

  def checkin_params
    params.require(:checkin).permit(:ponto_id, :quantia_coletada, :forma_pagamento, :notas)
  end

  def ocorrencia_params
    params.require(:ocorrencia).permit(:tipo, :descricao)
  end

  def despesa_params
    params.require(:despesa).permit(:tipo, :valor, :data_despesa, :notas)
  end
end
