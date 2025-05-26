class UsuariosController < ApplicationController
  before_action :authenticate_usuario!,:set_usuario, only: [:show, :edit, :update, :destroy,:create]


  def index
    @usuarios = Usuario.all
  end

  def show
  end

  def new
    @usuario = Usuario.new
  end

  def edit
  end

 def create
  @usuario = Usuario.new(usuario_params)

  if @usuario.save
    redirect_to usuarios_path, notice: 'Usuário criado com sucesso.'
  else
    render :new
  end
end


  def update
    if @usuario.update(usuario_params)
      redirect_to @usuario, notice: 'Usuário atualizado com sucesso.'
    else
      render :edit
    end
  end

  def destroy
    @usuario.destroy
    redirect_to usuarios_url, notice: 'Usuário excluído com sucesso.'
  end

  private

  def set_usuario
    @usuario = Usuario.find(params[:id])
  end

def usuario_params
  allowed = [:email, :nome, :tipo_usuario, :status]
  if params[:usuario][:password].present?
    allowed += [:password, :password_confirmation]
  end
  puts "PERMITINDO: #{allowed}"
  puts "PARAMS: #{params[:usuario]}"
  params.require(:usuario).permit(allowed)
end




end
