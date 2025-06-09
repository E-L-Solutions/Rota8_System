class ViagensController < ApplicationController
  before_action :authenticate_usuario!
  before_action :set_viagem, only: %i[ show edit update destroy ]

  def index
    @viagens = Viagem.includes(:rota).order(data_inicio: :desc)
    # Removida a inclusão de :usuarios para evitar o erro
  end

  def show
    # Carregamos os usuários diretamente via SQL para evitar problemas com o modelo
    @usuarios_da_viagem = Usuario.joins("INNER JOIN usuarios_viagens ON usuarios.id = usuarios_viagens.usuario_id")
                                .where("usuarios_viagens.viagem_id = ?", @viagem.id)
                                .select("usuarios.*, usuarios_viagens.papel")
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
    @usuarios_selecionados = Usuario.joins("INNER JOIN usuarios_viagens ON usuarios.id = usuarios_viagens.usuario_id")
                                   .where("usuarios_viagens.viagem_id = ?", @viagem.id)
                                   .select("usuarios.*, usuarios_viagens.papel")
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
        if params[:usuario_ids].present? && params[:papeis].present?
          params[:usuario_ids].each_with_index do |usuario_id, index|
            next if usuario_id.blank?
            papel = params[:papeis][index]
            next if papel.blank?
            
            # Inserir diretamente na tabela para evitar problemas com o modelo
            ActiveRecord::Base.connection.execute(
              "INSERT INTO usuarios_viagens (usuario_id, viagem_id, papel, data_entrada, created_at, updated_at) 
               VALUES (#{usuario_id}, #{@viagem.id}, '#{papel}', '#{Time.current}', '#{Time.current}', '#{Time.current}')"
            )
          end
        end
        
        format.html { redirect_to "/viagens/#{@viagem.id}", notice: "Viagem foi criada com sucesso." }
        format.json { render :show, status: :created, location: @viagem }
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
        if params[:usuario_ids].present? && params[:papeis].present?
          # Remover associações existentes
          ActiveRecord::Base.connection.execute("DELETE FROM usuarios_viagens WHERE viagem_id = #{@viagem.id}")
          
          # Criar novas associações
          params[:usuario_ids].each_with_index do |usuario_id, index|
            next if usuario_id.blank?
            papel = params[:papeis][index]
            next if papel.blank?
            
            # Inserir diretamente na tabela
            ActiveRecord::Base.connection.execute(
              "INSERT INTO usuarios_viagens (usuario_id, viagem_id, papel, data_entrada, created_at, updated_at) 
               VALUES (#{usuario_id}, #{@viagem.id}, '#{papel}', '#{Time.current}', '#{Time.current}', '#{Time.current}')"
            )
          end
        end
        
        format.html { redirect_to "/viagens/#{@viagem.id}", notice: "Viagem foi atualizada com sucesso." }
        format.json { render :show, status: :ok, location: @viagem }
      else
        @rotas = Rota.all || []
        @usuarios = Usuario.where(status: ['ativo', 'active']) || []
        format.html { render :edit, status: :unprocessable_entity }
        format.json { render json: @viagem.errors, status: :unprocessable_entity }
      end
    end
  end

def destroy
  @viagem = Viagem.find(params[:id])
  
  # Destroy associated UsuarioViagem records through the association
  @viagem.usuarios_viagens.destroy_all
  
  @viagem.destroy!

  respond_to do |format|
    format.html { redirect_to "/viagens", status: :see_other, notice: "Viagem foi excluída com sucesso." }
    format.json { head :no_content }
  end
rescue => e
  respond_to do |format|
    format.html { redirect_to "/viagens", status: :see_other, alert: "Erro ao excluir a viagem: #{e.message}" }
  end
end



  private

  def set_viagem
    @viagem = Viagem.find(params[:id])
  end

  def viagem_params
    params.require(:viagem).permit(:rota_id, :data_inicio, :status)
  end
end
