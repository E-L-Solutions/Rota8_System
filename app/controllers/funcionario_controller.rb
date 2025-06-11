class FuncionarioController < ApplicationController
  before_action :authenticate_usuario!
  before_action :verificar_funcionario
  before_action :carregar_usuario
  before_action :carregar_viagens, only: [:dashboard, :meus_checkins, :minhas_ocorrencias, :minhas_despesas]
  before_action :carregar_viagem_atual, only: [:dashboard, :checkin, :nova_ocorrencia, :nova_despesa]
  
  def dashboard
    @tem_viagens = tem_viagens?
    
    Rails.logger.info "=== DEBUG FUNCIONARIO DASHBOARD ==="
    Rails.logger.info "Usuario ID: #{@usuario.id}"
    Rails.logger.info "Usuario tipo: #{@usuario.tipo_usuario}"
    Rails.logger.info "Tem viagens: #{@tem_viagens}"
    Rails.logger.info "Viagem atual: #{@viagem_atual&.id}"
    Rails.logger.info "Total viagens: #{@viagens&.count || 0}"
    
    # Estatísticas
    @estatisticas = {
      checkins_hoje: contar_checkins_hoje,
      viagens_concluidas: contar_viagens_concluidas,
      total_coletado_mes: calcular_total_coletado_mes,
      ocorrencias_mes: contar_ocorrencias_mes
    }
    
    # Atividades recentes
    if @tem_viagens
      @checkins_realizados = Checkin.joins("INNER JOIN viagens ON viagens.id = checkins.viagem_id")
                                   .joins("INNER JOIN usuarios_viagens ON usuarios_viagens.viagem_id = viagens.id")
                                   .where("usuarios_viagens.usuario_id = ? AND checkins.status = 'concluido'", @usuario.id)
                                   .includes(:ponto)
                                   .order(hora_checkin: :desc)
                                   .limit(5)
      
      @ocorrencias_viagem = Ocorrencia.joins("INNER JOIN viagens ON viagens.id = ocorrencias.viagem_id")
                                     .joins("INNER JOIN usuarios_viagens ON usuarios_viagens.viagem_id = viagens.id")
                                     .where("usuarios_viagens.usuario_id = ?", @usuario.id)
                                     .order(hora_ocorrencia: :desc)
                                     .limit(5)
      
      @despesas_viagem = Despesa.joins("INNER JOIN viagens ON viagens.id = despesas.viagem_id")
                               .joins("INNER JOIN usuarios_viagens ON usuarios_viagens.viagem_id = viagens.id")
                               .where("usuarios_viagens.usuario_id = ?", @usuario.id)
                               .order(data_despesa: :desc)
                               .limit(5)
      
      # Viagens com estatísticas
      @minhas_viagens_com_stats = []
      
      viagens_do_usuario = @viagens.includes(:rota).order(data_inicio: :desc).limit(4)
      
      viagens_do_usuario.each do |viagem|
        stats = calcular_estatisticas_viagem(viagem)
        @minhas_viagens_com_stats << { viagem: viagem, estatisticas: stats }
      end
    else
      @checkins_realizados = []
      @ocorrencias_viagem = []
      @despesas_viagem = []
      @minhas_viagens_com_stats = []
    end
  end
  
  def meus_checkins
    @checkins = Checkin.joins("INNER JOIN viagens ON viagens.id = checkins.viagem_id")
                      .joins("INNER JOIN usuarios_viagens ON usuarios_viagens.viagem_id = viagens.id")
                      .where("usuarios_viagens.usuario_id = ?", @usuario.id)
                      .includes(:ponto, :viagem)
                      .order(hora_checkin: :desc)
                      .limit(20)
  end
  
  def minhas_ocorrencias
    @ocorrencias = Ocorrencia.joins("INNER JOIN viagens ON viagens.id = ocorrencias.viagem_id")
                            .joins("INNER JOIN usuarios_viagens ON usuarios_viagens.viagem_id = viagens.id")
                            .where("usuarios_viagens.usuario_id = ?", @usuario.id)
                            .includes(:viagem)
                            .order(hora_ocorrencia: :desc)
                            .limit(20)
  end
  
  def minhas_despesas
    @despesas = Despesa.joins("INNER JOIN viagens ON viagens.id = despesas.viagem_id")
                      .joins("INNER JOIN usuarios_viagens ON usuarios_viagens.viagem_id = viagens.id")
                      .where("usuarios_viagens.usuario_id = ?", @usuario.id)
                      .includes(:viagem)
                      .order(data_despesa: :desc)
                      .limit(20)
  end
  
  def checkin
    @viagem_id = params[:viagem_id] || (@viagem_atual&.id)
    
    unless @viagem_id
      flash[:alert] = "Nenhuma viagem ativa encontrada para realizar check-in."
      redirect_to funcionario_dashboard_path
      return
    end
    
    @viagem = Viagem.find_by(id: @viagem_id)
    
    unless @viagem && usuario_pertence_a_viagem?(@viagem)
      flash[:alert] = "Você não tem permissão para acessar esta viagem."
      redirect_to funcionario_dashboard_path
      return
    end
    
    @pontos = @viagem.rota&.pontos || []
    @checkin = Checkin.new(viagem_id: @viagem_id)
  end
  
  def create_checkin
    @checkin = Checkin.new(checkin_params)
    @checkin.hora_checkin = Time.current
    @checkin.status = 'pendente'
    
    # Verificar se o usuário pertence à viagem
    unless usuario_pertence_a_viagem?(Viagem.find_by(id: @checkin.viagem_id))
      flash[:alert] = "Você não tem permissão para criar check-ins nesta viagem."
      redirect_to funcionario_dashboard_path
      return
    end
    
    # Processar upload de recibo se fornecido
    if params[:checkin][:recibo].present?
      uploaded_file = params[:checkin][:recibo]
      
      # Criar diretório se não existir
      upload_dir = Rails.root.join('public', 'uploads', 'recibos')
      FileUtils.mkdir_p(upload_dir) unless Dir.exist?(upload_dir)
      
      # Gerar nome único para o arquivo
      file_extension = File.extname(uploaded_file.original_filename)
      filename = "recibo_#{@checkin.viagem_id}_#{Time.current.to_i}#{file_extension}"
      file_path = upload_dir.join(filename)
      
      # Salvar o arquivo
      File.open(file_path, 'wb') do |file|
        file.write(uploaded_file.read)
      end
      
      # Salvar o caminho relativo no banco
      @checkin.caminho_recibo = "/uploads/recibos/#{filename}"
    end
    
    if @checkin.save
      flash[:notice] = "Check-in realizado com sucesso!"
      redirect_to funcionario_dashboard_path
    else
      @viagem = Viagem.find_by(id: @checkin.viagem_id)
      @pontos = @viagem.rota&.pontos || []
      flash.now[:alert] = "Erro ao realizar check-in: #{@checkin.errors.full_messages.join(', ')}"
      render :checkin
    end
  end
  
  def checkout
    @checkin = Checkin.find(params[:id])
    
    Rails.logger.info "=== DEBUG CHECKOUT ==="
    Rails.logger.info "Checkin ID: #{@checkin.id}"
    Rails.logger.info "Status atual: #{@checkin.status}"
    Rails.logger.info "Usuario ID: #{@usuario.id}"
    
    # Verificar se o usuário pertence à viagem do checkin
    unless usuario_pertence_a_viagem?(@checkin.viagem)
      flash[:alert] = "Você não tem permissão para fazer checkout neste check-in."
      redirect_to funcionario_meus_checkins_path
      return
    end
    
    # Verificar se o checkin está pendente
    unless @checkin.status == 'pendente'
      flash[:alert] = "Este check-in não está pendente de checkout."
      redirect_to funcionario_meus_checkins_path
      return
    end
    
    @checkin.hora_checkout = Time.current
    @checkin.status = 'concluido'
    
    if @checkin.save
      Rails.logger.info "Checkout realizado com sucesso: #{@checkin.id}"
      flash[:notice] = "Checkout realizado com sucesso!"
    else
      Rails.logger.error "Erro ao realizar checkout: #{@checkin.errors.full_messages}"
      flash[:alert] = "Erro ao realizar checkout: #{@checkin.errors.full_messages.join(', ')}"
    end
    
    redirect_to funcionario_meus_checkins_path
  end
  
  def cancelar_checkin
    @checkin = Checkin.find(params[:id])
    
    Rails.logger.info "=== DEBUG CANCELAR CHECKIN ==="
    Rails.logger.info "Checkin ID: #{@checkin.id}"
    Rails.logger.info "Status atual: #{@checkin.status}"
    Rails.logger.info "Usuario ID: #{@usuario.id}"
    
    # Verificar se o usuário pertence à viagem do checkin
    unless usuario_pertence_a_viagem?(@checkin.viagem)
      flash[:alert] = "Você não tem permissão para cancelar este check-in."
      redirect_to funcionario_meus_checkins_path
      return
    end
    
    # Verificar se o checkin pode ser cancelado
    unless @checkin.status == 'pendente'
      flash[:alert] = "Apenas check-ins pendentes podem ser cancelados."
      redirect_to funcionario_meus_checkins_path
      return
    end
    
    @checkin.status = 'cancelado'
    
    if @checkin.save
      Rails.logger.info "Checkin cancelado com sucesso: #{@checkin.id}"
      flash[:notice] = "Check-in cancelado com sucesso!"
    else
      Rails.logger.error "Erro ao cancelar checkin: #{@checkin.errors.full_messages}"
      flash[:alert] = "Erro ao cancelar check-in: #{@checkin.errors.full_messages.join(', ')}"
    end
    
    redirect_to funcionario_meus_checkins_path
  end
  
  def editar_checkin
    @checkin = Checkin.find(params[:id])
    
    # Verificar se o usuário pertence à viagem do checkin
    unless usuario_pertence_a_viagem?(@checkin.viagem)
      flash[:alert] = "Você não tem permissão para editar este check-in."
      redirect_to funcionario_meus_checkins_path
      return
    end
    
    # Verificar se o checkin pode ser editado
    unless @checkin.status == 'pendente'
      flash[:alert] = "Apenas check-ins pendentes podem ser editados."
      redirect_to funcionario_meus_checkins_path
      return
    end
    
    @viagem = @checkin.viagem
    @pontos = @viagem.rota&.pontos || []
  end
  
  def atualizar_checkin
    @checkin = Checkin.find(params[:id])
    
    Rails.logger.info "=== DEBUG ATUALIZAR CHECKIN ==="
    Rails.logger.info "Checkin ID: #{@checkin.id}"
    Rails.logger.info "Params: #{checkin_params.inspect}"
    
    # Verificar se o usuário pertence à viagem do checkin
    unless usuario_pertence_a_viagem?(@checkin.viagem)
      flash[:alert] = "Você não tem permissão para editar este check-in."
      redirect_to funcionario_meus_checkins_path
      return
    end
    
    # Verificar se o checkin pode ser editado
    unless @checkin.status == 'pendente'
      flash[:alert] = "Apenas check-ins pendentes podem ser editados."
      redirect_to funcionario_meus_checkins_path
      return
    end
    
    # Processar upload de recibo se fornecido
    if params[:checkin][:recibo].present?
      uploaded_file = params[:checkin][:recibo]
      
      # Criar diretório se não existir
      upload_dir = Rails.root.join('public', 'uploads', 'recibos')
      FileUtils.mkdir_p(upload_dir) unless Dir.exist?(upload_dir)
      
      # Gerar nome único para o arquivo
      file_extension = File.extname(uploaded_file.original_filename)
      filename = "recibo_#{@checkin.viagem_id}_#{Time.current.to_i}#{file_extension}"
      file_path = upload_dir.join(filename)
      
      # Salvar o arquivo
      File.open(file_path, 'wb') do |file|
        file.write(uploaded_file.read)
      end
      
      # Remover arquivo antigo se existir
      if @checkin.caminho_recibo.present?
        old_file_path = Rails.root.join('public', @checkin.caminho_recibo.gsub('/', ''))
        File.delete(old_file_path) if File.exist?(old_file_path)
      end
      
      # Salvar o caminho relativo no banco
      @checkin.caminho_recibo = "/uploads/recibos/#{filename}"
    end
    
    if @checkin.update(checkin_params)
      Rails.logger.info "Checkin atualizado com sucesso: #{@checkin.id}"
      flash[:notice] = "Check-in atualizado com sucesso!"
      redirect_to funcionario_meus_checkins_path
    else
      Rails.logger.error "Erro ao atualizar checkin: #{@checkin.errors.full_messages}"
      @viagem = @checkin.viagem
      @pontos = @viagem.rota&.pontos || []
      flash.now[:alert] = "Erro ao atualizar check-in: #{@checkin.errors.full_messages.join(', ')}"
      render :editar_checkin
    end
  end
  
  def nova_ocorrencia
    @viagem_id = params[:viagem_id] || (@viagem_atual&.id)
    
    unless @viagem_id
      flash[:alert] = "Nenhuma viagem ativa encontrada para registrar ocorrência."
      redirect_to funcionario_dashboard_path
      return
    end
    
    @viagem = Viagem.find_by(id: @viagem_id)
    
    unless @viagem && usuario_pertence_a_viagem?(@viagem)
      flash[:alert] = "Você não tem permissão para acessar esta viagem."
      redirect_to funcionario_dashboard_path
      return
    end
    
    @ocorrencia = Ocorrencia.new(viagem_id: @viagem_id, hora_ocorrencia: Time.current)
    @viagens_disponiveis = obter_viagens_disponiveis
  end
  
  def create_ocorrencia
    @ocorrencia = Ocorrencia.new(ocorrencia_params.except(:anexo))
    
    Rails.logger.info "=== DEBUG CREATE OCORRENCIA ==="
    Rails.logger.info "Params: #{ocorrencia_params.inspect}"
    Rails.logger.info "Ocorrencia: #{@ocorrencia.inspect}"
    
    # Verificar se o usuário pertence à viagem
    unless usuario_pertence_a_viagem?(Viagem.find_by(id: @ocorrencia.viagem_id))
      flash[:alert] = "Você não tem permissão para criar ocorrências nesta viagem."
      redirect_to funcionario_dashboard_path
      return
    end
    
    # Processar upload de anexo se fornecido
    if params[:ocorrencia][:anexo].present?
      uploaded_file = params[:ocorrencia][:anexo]
      
      # Criar diretório se não existir
      upload_dir = Rails.root.join('public', 'uploads', 'ocorrencias')
      FileUtils.mkdir_p(upload_dir) unless Dir.exist?(upload_dir)
      
      # Gerar nome único para o arquivo
      file_extension = File.extname(uploaded_file.original_filename)
      filename = "ocorrencia_#{@ocorrencia.viagem_id}_#{Time.current.to_i}#{file_extension}"
      file_path = upload_dir.join(filename)
      
      # Salvar o arquivo
      File.open(file_path, 'wb') do |file|
        file.write(uploaded_file.read)
      end
      
      # Salvar o caminho relativo no banco
      @ocorrencia.caminho_anexo = "/uploads/ocorrencias/#{filename}"
    end
    
    if @ocorrencia.save
      Rails.logger.info "Ocorrencia salva com sucesso: #{@ocorrencia.id}"
      flash[:notice] = "Ocorrência registrada com sucesso!"
      redirect_to funcionario_dashboard_path
    else
      Rails.logger.error "Erro ao salvar ocorrencia: #{@ocorrencia.errors.full_messages}"
      @viagem = Viagem.find_by(id: @ocorrencia.viagem_id)
      flash.now[:alert] = "Erro ao registrar ocorrência: #{@ocorrencia.errors.full_messages.join(', ')}"
      render :nova_ocorrencia
    end
  end
  
  def nova_despesa
    @viagem_id = params[:viagem_id] || (@viagem_atual&.id)
    
    unless @viagem_id
      flash[:alert] = "Nenhuma viagem ativa encontrada para registrar despesa."
      redirect_to funcionario_dashboard_path
      return
    end
    
    @viagem = Viagem.find_by(id: @viagem_id)
    
    unless @viagem && usuario_pertence_a_viagem?(@viagem)
      flash[:alert] = "Você não tem permissão para acessar esta viagem."
      redirect_to funcionario_dashboard_path
      return
    end
    
    @despesa = Despesa.new(viagem_id: @viagem_id, data_despesa: Time.current)
    @viagens_disponiveis = obter_viagens_disponiveis
  end
  
  def create_despesa
    @despesa = Despesa.new(despesa_params)
    
    Rails.logger.info "=== DEBUG CREATE DESPESA ==="
    Rails.logger.info "Params: #{despesa_params.inspect}"
    Rails.logger.info "Despesa: #{@despesa.inspect}"
    
    # Verificar se o usuário pertence à viagem
    unless usuario_pertence_a_viagem?(Viagem.find_by(id: @despesa.viagem_id))
      flash[:alert] = "Você não tem permissão para criar despesas nesta viagem."
      redirect_to funcionario_dashboard_path
      return
    end
    
    if @despesa.save
      Rails.logger.info "Despesa salva com sucesso: #{@despesa.id}"
      flash[:notice] = "Despesa registrada com sucesso!"
      redirect_to funcionario_dashboard_path
    else
      Rails.logger.error "Erro ao salvar despesa: #{@despesa.errors.full_messages}"
      @viagem = Viagem.find_by(id: @despesa.viagem_id)
      flash.now[:alert] = "Erro ao registrar despesa: #{@despesa.errors.full_messages.join(', ')}"
      render :nova_despesa
    end
  end
  
  private
  
  def verificar_funcionario
    unless current_usuario && current_usuario.funcionario?
      flash[:alert] = "Acesso negado. Você não tem permissão para acessar esta área."
      redirect_to root_path
    end
  end
  
  def carregar_usuario
    @usuario = current_usuario
  end
  
  def carregar_viagens
    @viagens = Viagem.joins("INNER JOIN usuarios_viagens ON usuarios_viagens.viagem_id = viagens.id")
                    .where("usuarios_viagens.usuario_id = ?", @usuario.id)
                    .distinct
    
    Rails.logger.info "=== CARREGAR VIAGENS ==="
    Rails.logger.info "Usuario ID: #{@usuario.id}"
    Rails.logger.info "Query SQL: SELECT DISTINCT viagens.* FROM viagens INNER JOIN usuarios_viagens ON usuarios_viagens.viagem_id = viagens.id WHERE usuarios_viagens.usuario_id = #{@usuario.id}"
    Rails.logger.info "Viagens encontradas: #{@viagens.count}"
    @viagens.each { |v| Rails.logger.info "Viagem ID: #{v.id}, Status: #{v.status}" }
  end
  
  def carregar_viagem_atual
    @viagem_atual = Viagem.joins("INNER JOIN usuarios_viagens ON usuarios_viagens.viagem_id = viagens.id")
                         .where("usuarios_viagens.usuario_id = ? AND viagens.status IN ('planejada', 'em_andamento')", @usuario.id)
                         .order(data_inicio: :desc)
                         .first
    
    Rails.logger.info "=== CARREGAR VIAGEM ATUAL ==="
    Rails.logger.info "Viagem atual ID: #{@viagem_atual&.id}"
    Rails.logger.info "Viagem atual status: #{@viagem_atual&.status}"
  end
  
  def tem_viagens?
    count = ActiveRecord::Base.connection.select_value(
      "SELECT COUNT(*) FROM usuarios_viagens WHERE usuario_id = #{@usuario.id}"
    ).to_i
    
    Rails.logger.info "=== TEM VIAGENS? ==="
    Rails.logger.info "Count de viagens: #{count}"
    Rails.logger.info "Resultado: #{count > 0}"
    
    count > 0
  end
  
  def usuario_pertence_a_viagem?(viagem)
    return false unless viagem
    
    result = ActiveRecord::Base.connection.select_value(
      "SELECT COUNT(*) FROM usuarios_viagens WHERE usuario_id = #{@usuario.id} AND viagem_id = #{viagem.id}"
    ).to_i > 0
    
    Rails.logger.info "=== USUARIO PERTENCE A VIAGEM? ==="
    Rails.logger.info "Usuario ID: #{@usuario.id}, Viagem ID: #{viagem.id}"
    Rails.logger.info "Resultado: #{result}"
    
    result
  end
  
  def contar_checkins_hoje
    inicio_dia = Date.current.beginning_of_day
    fim_dia = Date.current.end_of_day
    
    Checkin.joins("INNER JOIN viagens ON viagens.id = checkins.viagem_id")
          .joins("INNER JOIN usuarios_viagens ON usuarios_viagens.viagem_id = viagens.id")
          .where("usuarios_viagens.usuario_id = ? AND checkins.hora_checkin BETWEEN ? AND ? AND checkins.status = 'concluido'", 
                 @usuario.id, inicio_dia, fim_dia)
          .count
  end
  
  def contar_viagens_concluidas
    Viagem.joins("INNER JOIN usuarios_viagens ON usuarios_viagens.viagem_id = viagens.id")
         .where("usuarios_viagens.usuario_id = ? AND viagens.status = 'concluida'", @usuario.id)
         .count
  end
  
  def calcular_total_coletado_mes
    inicio_mes = Date.current.beginning_of_month
    fim_mes = Date.current.end_of_month
    
    Checkin.joins("INNER JOIN viagens ON viagens.id = checkins.viagem_id")
        .joins("INNER JOIN usuarios_viagens ON usuarios_viagens.viagem_id = viagens.id")
        .where("usuarios_viagens.usuario_id = ? AND checkins.hora_checkin BETWEEN ? AND ? AND checkins.status = 'concluido'", 
               @usuario.id, inicio_mes, fim_mes)
        .sum(:quantia_coletada) || 0
  end
  
  def contar_ocorrencias_mes
    inicio_mes = Date.current.beginning_of_month
    fim_mes = Date.current.end_of_month
    
    Ocorrencia.joins("INNER JOIN viagens ON viagens.id = ocorrencias.viagem_id")
             .joins("INNER JOIN usuarios_viagens ON usuarios_viagens.viagem_id = viagens.id")
             .where("usuarios_viagens.usuario_id = ? AND ocorrencias.hora_ocorrencia BETWEEN ? AND ?", 
                    @usuario.id, inicio_mes, fim_mes)
             .count
  end
  
  def calcular_estatisticas_viagem(viagem)
    # Total de pontos na rota
    total_pontos = viagem.rota ? viagem.rota.pontos.count : 0
    
    # Check-ins concluídos (excluindo cancelados)
    checkins_concluidos = Checkin.where(viagem_id: viagem.id, status: 'concluido').count
    
    # Progresso
    progresso = total_pontos > 0 ? ((checkins_concluidos.to_f / total_pontos) * 100).round : 0
    
    # Valores financeiros (excluindo cancelados)
    total_coletado = Checkin.where(viagem_id: viagem.id, status: 'concluido').sum(:quantia_coletada) || 0
    total_despesas = Despesa.where(viagem_id: viagem.id).sum(:valor) || 0
    lucro = total_coletado - total_despesas
    
    # Ocorrências
    total_ocorrencias = Ocorrencia.where(viagem_id: viagem.id).count
    
    {
      total_checkins: total_pontos,
      checkins_concluidos: checkins_concluidos,
      progresso_checkins: progresso,
      total_coletado: total_coletado,
      total_despesas: total_despesas,
      lucro: lucro,
      total_ocorrencias: total_ocorrencias
    }
  end
  
  def checkin_params
    params.require(:checkin).permit(:viagem_id, :ponto_id, :quantia_coletada, :forma_pagamento, :notas)
  end
  
  def ocorrencia_params
    params.require(:ocorrencia).permit(:viagem_id, :tipo, :descricao, :hora_ocorrencia, :anexo)
  end
  
  def despesa_params
    params.require(:despesa).permit(:viagem_id, :tipo, :valor, :data_despesa, :notas)
  end

  def obter_viagens_disponiveis
    Viagem.joins("INNER JOIN usuarios_viagens ON usuarios_viagens.viagem_id = viagens.id")
          .where("usuarios_viagens.usuario_id = ?", @usuario.id)
          .includes(:rota)
          .order(:data_inicio)
  end
end
