class DashboardController < ApplicationController
  before_action :authenticate_usuario!
  
  def index
    # Estatísticas gerais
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
    
    # Dados para o mapa de rotas
    @rotas_com_pontos = []
    
    # Buscar rotas dos últimos 3 meses
    Rota.includes(pontos_rotas: :ponto).limit(5).each do |rota|
      pontos = rota.pontos_rotas.map do |pr|
        ponto = pr.ponto
        {
          nome: ponto.nome_cliente,
          endereco: ponto.endereco,
          latitude: ponto.latitude.to_f,
          longitude: ponto.longitude.to_f
        }
      end
      
      @rotas_com_pontos << {
        nome: rota.nome_rota,
        pontos: pontos
      }
    end
    
    # Dados para o carrossel de viagens mensais
    meses = 3.downto(0).map { |i| Date.current.beginning_of_month - i.months }
    
    @viagens_por_mes = meses.map do |mes|
      {
        mes: I18n.l(mes, format: '%B/%Y'),
        total: Viagem.where(data_inicio: mes.beginning_of_month..mes.end_of_month).count,
        concluidas: Viagem.where(data_inicio: mes.beginning_of_month..mes.end_of_month, status: 'concluida').count,
        ativas: Viagem.where(data_inicio: mes.beginning_of_month..mes.end_of_month, status: 'em_andamento').count,
        planejadas: Viagem.where(data_inicio: mes.beginning_of_month..mes.end_of_month, status: 'planejada').count
      }
    end
    
    # Tendências (comparação com mês anterior)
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
  end
end
