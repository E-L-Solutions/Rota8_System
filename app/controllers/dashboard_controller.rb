class DashboardController < ApplicationController
  before_action :authenticate_usuario!
  
  def index
    @stats = {
      total_usuarios: Usuario.count,
      total_pontos: Ponto.count,
      total_rotas: Rota.count,
      viagens_ativas: Viagem.ativas.count,
      viagens_hoje: Viagem.hoje.count
    }
    
    @viagens_recentes = Viagem.includes(:rota, :usuarios)
                              .order(data_inicio: :desc)
                              .limit(5)
    
    @pontos_ativos = Ponto.where(status: 'ativo').limit(10)
    
    @despesas_mes = Despesa.joins(:viagem)
                           .where(data_despesa: Date.current.beginning_of_month..Date.current.end_of_month)
                           .sum(:valor)
  end
end
