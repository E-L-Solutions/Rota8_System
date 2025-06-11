class UsuariosController < ApplicationController
  before_action :authenticate_usuario!
  before_action :admin_required
  before_action :set_usuario, only: %i[ show edit update destroy ]

  def index
    @usuarios = Usuario.all.order(:nome)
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

    respond_to do |format|
      if @usuario.save
        format.html { redirect_to usuarios_path, notice: "Usuário foi criado com sucesso." }
        format.json { render :show, status: :created, location: @usuario }
      else
        format.html { render :new, status: :unprocessable_entity }
        format.json { render json: @usuario.errors, status: :unprocessable_entity }
      end
    end
  end

  def update
    # Para atualização, permitir atualizar sem senha se não fornecida
    if usuario_params[:password].blank?
      params_without_password = usuario_params.except(:password, :password_confirmation)
      success = @usuario.update_without_password(params_without_password)
    else
      success = @usuario.update(usuario_params)
    end

    respond_to do |format|
      if success
        format.html { redirect_to usuarios_path, notice: "Usuário foi atualizado com sucesso." }
        format.json { render :show, status: :ok, location: @usuario }
      else
        format.html { render :edit, status: :unprocessable_entity }
        format.json { render json: @usuario.errors, status: :unprocessable_entity }
      end
    end
  end

  def destroy
    @usuario.destroy!

    respond_to do |format|
      format.html { redirect_to usuarios_path, status: :see_other, notice: "Usuário foi excluído com sucesso." }
      format.json { head :no_content }
    end
  end

  private

  def set_usuario
    @usuario = Usuario.find(params[:id])
  end

  def usuario_params
    params.require(:usuario).permit(:nome, :email, :password, :password_confirmation, :tipo_usuario, :status)
  end

  def admin_required
    unless current_usuario&.admin?
      redirect_to root_path, alert: 'Acesso negado.'
    end
  end
end
