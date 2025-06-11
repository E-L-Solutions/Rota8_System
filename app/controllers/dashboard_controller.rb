class DashboardController < ApplicationController
  before_action :authenticate_usuario!
  
  def index
    # Estatísticas gerais com tratamento de erro
    @stats = {
      total_usuarios: Usuario.count,
      total_mesas: Mesa.count,
      total_pontos: Ponto.count,
      total_rotas: Rota.count
    }
    
    # Viagens (usando strings conforme o schema)
    @viagens_stats = {
      viagens_hoje: Viagem.where(data_inicio: Date.current.beginning_of_day..Date.current.end_of_day).count,
      viagens_ativas: Viagem.where(status: 'em_andamento').count,
      viagens_planejadas: Viagem.where(status: 'planejada').count,
      viagens_concluidas: Viagem.where(status: 'concluida').count,
      viagens_mes: Viagem.where(data_inicio: Date.current.beginning_of_month..Date.current.end_of_month).count
    }
    
    # Mesas por situação (usando strings conforme o schema)
    @mesas_stats = {
      disponiveis: Mesa.where(situacao: 'disponivel').count,
      alugadas: Mesa.where(situacao: 'alugada').count,
      manutencao: Mesa.where(situacao: 'em_manutencao').count
    }
    
    # Financeiro do mês atual
    begin
      coletas_mes = Checkin.where(created_at: Date.current.beginning_of_month..Date.current.end_of_month)
                      .sum(:quantia_coletada) || 0
      despesas_mes = Despesa.where(data_despesa: Date.current.beginning_of_month..Date.current.end_of_month)
                       .sum(:valor) || 0
      
      @financeiro_mes = {
        total_coletas: coletas_mes,
        total_despesas: despesas_mes,
        lucro_bruto: coletas_mes - despesas_mes
      }
    rescue => e
      Rails.logger.error("Erro ao calcular financeiro: #{e.message}")
      @financeiro_mes = { total_coletas: 0, total_despesas: 0, lucro_bruto: 0 }
    end
    
    # Atividades recentes
    @viagens_recentes = Viagem.includes(:rota)
                            .order(created_at: :desc)
                            .limit(5)
  
    @ocorrencias_recentes = Ocorrencia.order(created_at: :desc)
                                   .limit(5)
  
    # Pontos ativos (usando string conforme o schema)
    @pontos_ativos = Ponto.where(status: 'ativo').limit(10)
    
    # Mesas por ponto (com tratamento de erro)
    begin
      @mesas_por_ponto = Mesa.joins(:ponto)
                            .group('pontos.nome_cliente')
                            .count
                            .to_a
                            .first(5) || []
    rescue => e
      Rails.logger.error("Erro ao buscar mesas por ponto: #{e.message}")
      @mesas_por_ponto = []
    end
    
    # Estatísticas adicionais para o dashboard
    @checkins_hoje = Checkin.where(created_at: Date.current.beginning_of_day..Date.current.end_of_day).count
    @despesas_hoje = Despesa.where(data_despesa: Date.current.beginning_of_day..Date.current.end_of_day).sum(:valor) || 0
    @ocorrencias_mes = Ocorrencia.where(created_at: Date.current.beginning_of_month..Date.current.end_of_month).count
    
    # Dados para o mapa de rotas (simplificado)
    @rotas_com_pontos = []
    
    begin
      # Buscar rotas com pontos válidos
      Rota.includes(pontos_rotas: :ponto).limit(5).each do |rota|
        pontos = rota.pontos_rotas.map do |pr|
          ponto = pr.ponto
          next unless ponto.latitude.present? && ponto.longitude.present?
          
          {
            nome: ponto.nome_cliente,
            endereco: ponto.endereco,
            latitude: ponto.latitude.to_f,
            longitude: ponto.longitude.to_f
          }
        end.compact
        
        if pontos.any?
          @rotas_com_pontos << {
            nome: rota.nome_rota,
            pontos: pontos
          }
        end
      end
    rescue => e
      Rails.logger.error("Erro ao buscar rotas com pontos: #{e.message}")
      @rotas_com_pontos = []
    end

    # Viagens recentes com estatísticas detalhadas
    @viagens_com_estatisticas = []

    begin
      viagens_recentes = Viagem.includes(:rota, :checkins, :despesas, :ocorrencias).order(created_at: :desc).limit(6)

      viagens_recentes.each do |viagem|
        # Total de pontos na rota
        total_pontos = 0
        if viagem.rota
          begin
            # Contar pontos através da associação pontos_rotas
            total_pontos = viagem.rota.pontos_rotas.count
            # Alternativa: contar diretamente os pontos
            # total_pontos = viagem.rota.pontos.count
          rescue => e
            Rails.logger.error("Erro ao contar pontos da rota #{viagem.rota.id}: #{e.message}")
            total_pontos = 0
          end
        end
        
        # Check-ins realizados
        checkins_realizados = viagem.checkins.count 
        
        # Check-ins concluídos
        checkins_concluidos = viagem.checkins.where(status: 'concluido').count
        
        # Progresso de check-ins
        progresso_checkins = total_pontos > 0 ? ((checkins_concluidos.to_f / total_pontos) * 100).round : 0

        # Valores financeiros
        total_coletado = viagem.checkins.sum(:quantia_coletada) || 0
        total_despesas = viagem.despesas.sum(:valor) || 0
        total_ocorrencias = viagem.ocorrencias.count
        
        # Contar funcionários usando SQL direto
        funcionarios_count = 0
        begin
          funcionarios_count = ActiveRecord::Base.connection.select_value(
            "SELECT COUNT(*) FROM usuarios_viagens WHERE viagem_id = #{viagem.id} AND data_saida IS NULL"
          ).to_i
        rescue => e
          Rails.logger.error("Erro ao contar funcionários: #{e.message}")
        end

        # Buscar ocorrências da viagem para o popup
        ocorrencias_viagem = []
        begin
          ocorrencias_viagem = viagem.ocorrencias.includes(:usuario).order(created_at: :desc).map do |ocorrencia|
            {
              id: ocorrencia.id,
              tipo: ocorrencia.tipo || "Ocorrência",
              descricao: ocorrencia.descricao || "",
              created_at: ocorrencia.created_at,
              usuario_nome: ocorrencia.usuario&.nome || "Usuário não identificado"
            }
          end
        rescue => e
          Rails.logger.error("Erro ao buscar ocorrências: #{e.message}")
        end

        @viagens_com_estatisticas << {
          viagem: viagem,
          estatisticas: {
            total_pontos: total_pontos,
            total_checkins: checkins_realizados,
            checkins_concluidos: checkins_concluidos,
            progresso_checkins: progresso_checkins, 
            total_coletado: total_coletado,
            total_despesas: total_despesas,
            lucro: total_coletado - total_despesas,
            total_ocorrencias: total_ocorrencias,
            funcionarios_count: funcionarios_count,
            ocorrencias: ocorrencias_viagem
          }
        }
      end
    rescue => e
      Rails.logger.error("Erro ao buscar viagens com estatísticas: #{e.message}")
      @viagens_com_estatisticas = []
    end
    
    # Tendências (comparação com mês anterior)
    begin
      mes_atual = Date.current.beginning_of_month
      mes_anterior = mes_atual - 1.month
      
      coletas_mes_anterior = Checkin.where(created_at: mes_anterior.beginning_of_month..mes_anterior.end_of_month)
                               .sum(:quantia_coletada) || 0
      
      despesas_mes_anterior = Despesa.where(data_despesa: mes_anterior.beginning_of_month..mes_anterior.end_of_month)
                                 .sum(:valor) || 0
      
      @tendencias = {
        coletas: coletas_mes > 0 && coletas_mes_anterior > 0 ? ((coletas_mes - coletas_mes_anterior) / coletas_mes_anterior * 100).round(1) : 0,
        despesas: despesas_mes > 0 && despesas_mes_anterior > 0 ? ((despesas_mes - despesas_mes_anterior) / despesas_mes_anterior * 100).round(1) : 0
      }
    rescue => e
      Rails.logger.error("Erro ao calcular tendências: #{e.message}")
      @tendencias = { coletas: 0, despesas: 0 }
    end
  end
end
