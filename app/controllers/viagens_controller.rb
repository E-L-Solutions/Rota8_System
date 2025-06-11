class ViagensController < ApplicationController
  before_action :authenticate_usuario!
  before_action :set_viagem, only: %i[ show edit update destroy ocorrencias ]

  def index
    @viagens = Viagem.includes(:rota).order(data_inicio: :desc)
  end

  def show
    # Carregamos os usuários da viagem usando o método do modelo
    @usuarios_da_viagem = @viagem.funcionarios_ativos
  end

  def new
    unless current_usuario.admin?
      redirect_to "/viagens", alert: 'Acesso negado.'
      return
    end
    
    @viagem = Viagem.new
    @rotas = Rota.all || []
    @usuarios = Usuario.where(status: ['ativo', 'active']) || []
  end

  def edit
    unless current_usuario.admin?
      redirect_to "/viagens", alert: 'Acesso negado.'
      return
    end
    
    @rotas = Rota.all || []
    @usuarios = Usuario.where(status: ['ativo', 'active']) || []
    
    # Carregamos os usuários já associados
    @usuarios_selecionados = @viagem.funcionarios_ativos
  end

  def create
    unless current_usuario.admin?
      redirect_to "/viagens", alert: 'Acesso negado.'
      return
    end

    @viagem = Viagem.new(viagem_params)

    respond_to do |format|
      if @viagem.save
        # Criar associações de usuários se fornecidas
        if criar_associacoes_usuarios
          format.html { redirect_to "/viagens/#{@viagem.id}", notice: "Viagem foi criada com sucesso." }
          format.json { render :show, status: :created, location: @viagem }
        else
          @viagem.destroy
          @rotas = Rota.all || []
          @usuarios = Usuario.where(status: ['ativo', 'active']) || []
          format.html { render :new, status: :unprocessable_entity, alert: "Erro ao associar funcionários." }
          format.json { render json: { error: "Erro ao criar associações" }, status: :unprocessable_entity }
        end
      else
        @rotas = Rota.all || []
        @usuarios = Usuario.where(status: ['ativo', 'active']) || []
        format.html { render :new, status: :unprocessable_entity }
        format.json { render json: @viagem.errors, status: :unprocessable_entity }
      end
    end
  end

  def update
    unless current_usuario.admin?
      redirect_to "/viagens", alert: 'Acesso negado.'
      return
    end

    respond_to do |format|
      if @viagem.update(viagem_params)
        # Atualizar associações de usuários
        if atualizar_associacoes_usuarios
          format.html { redirect_to "/viagens/#{@viagem.id}", notice: "Viagem foi atualizada com sucesso." }
          format.json { render :show, status: :ok, location: @viagem }
        else
          format.html { redirect_to edit_viagem_path(@viagem), alert: "Erro ao atualizar funcionários." }
          format.json { render json: { error: "Erro ao atualizar associações" }, status: :unprocessable_entity }
        end
      else
        @rotas = Rota.all || []
        @usuarios = Usuario.where(status: ['ativo', 'active']) || []
        format.html { render :edit, status: :unprocessable_entity }
        format.json { render json: @viagem.errors, status: :unprocessable_entity }
      end
    end
  end

  def destroy
    # Remove associações primeiro
    begin
      ActiveRecord::Base.connection.execute("DELETE FROM usuarios_viagens WHERE viagem_id = #{@viagem.id}")
      @viagem.destroy!

      respond_to do |format|
        format.html { redirect_to "/viagens", status: :see_other, notice: "Viagem foi excluída com sucesso." }
        format.json { head :no_content }
      end
    rescue => e
      respond_to do |format|
        format.html { redirect_to "/viagens", status: :see_other, alert: "Erro ao excluir a viagem: #{e.message}" }
        format.json { render json: { error: e.message }, status: :unprocessable_entity }
      end
    end
  end

  def ocorrencias
    @ocorrencias = Ocorrencia.joins(:viagem)
                             .where(viagem_id: @viagem.id)
                             .order(created_at: :desc)
    
    respond_to do |format|
      format.json { 
        render json: @ocorrencias.map { |ocorrencia|
          {
            id: ocorrencia.id,
            tipo: ocorrencia.tipo,
            descricao: ocorrencia.descricao,
            created_at: ocorrencia.created_at,
            usuario_nome: ocorrencia.usuario&.nome
          }
        }
      }
    end
  end

  private

  def set_viagem
    @viagem = Viagem.find(params[:id])
  end

  def viagem_params
    params.require(:viagem).permit(:rota_id, :data_inicio, :status)
  end

  def criar_associacoes_usuarios
    return true unless params[:usuario_ids].present? && params[:papeis].present?
    
    usuarios_adicionados = []
    
    begin
      params[:usuario_ids].each_with_index do |usuario_id, index|
        next if usuario_id.blank?
        
        # Verifica se o usuário já foi adicionado (evita duplicatas)
        next if usuarios_adicionados.include?(usuario_id.to_i)
        
        papel = params[:papeis][index]
        next if papel.blank?
        
        # Verifica se o usuário existe
        usuario = Usuario.find_by(id: usuario_id)
        next unless usuario
        
        # Cria a associação diretamente via SQL para evitar problemas de autoload
        ActiveRecord::Base.connection.execute(
          "INSERT INTO usuarios_viagens (usuario_id, viagem_id, papel, data_entrada, created_at, updated_at) 
           VALUES (#{usuario_id}, #{@viagem.id}, '#{papel}', '#{Time.current.strftime('%Y-%m-%d %H:%M:%S')}', '#{Time.current.strftime('%Y-%m-%d %H:%M:%S')}', '#{Time.current.strftime('%Y-%m-%d %H:%M:%S')}')"
        )
        
        usuarios_adicionados << usuario_id.to_i
      end
      
      true
    rescue => e
      Rails.logger.error "Erro ao criar associações: #{e.message}"
      false
    end
  end

  def atualizar_associacoes_usuarios
    return true unless params[:usuario_ids].present? && params[:papeis].present?
    
    begin
      # Remove associações existentes via SQL
      ActiveRecord::Base.connection.execute("DELETE FROM usuarios_viagens WHERE viagem_id = #{@viagem.id}")
      
      # Cria novas associações
      criar_associacoes_usuarios
    rescue => e
      Rails.logger.error "Erro ao atualizar associações: #{e.message}"
      false
    end
  end
end
