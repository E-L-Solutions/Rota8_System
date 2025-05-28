namespace :db do
  desc "Redefine a senha do usuário admin"
  task reset_admin_password: :environment do
    admin = Usuario.find_by(email: 'admin@dev.com')
    
    if admin
      nova_senha = '123456'
      admin.password = nova_senha
      admin.password_confirmation = nova_senha
      
      if admin.save
        puts "Senha do usuário admin@dev.com redefinida para: #{nova_senha}"
      else
        puts "Erro ao redefinir senha: #{admin.errors.full_messages.join(', ')}"
      end
    else
      puts "Usuário admin@dev.com não encontrado"
    end
  end
end
