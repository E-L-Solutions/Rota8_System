namespace :db do
  desc "Check if users were created correctly"
  task check_users: :environment do
    puts "Verificando usuários no banco de dados..."
    puts "Total de usuários: #{Usuario.count}"
    
    Usuario.all.each do |user|
      puts "ID: #{user.id}, Nome: #{user.nome}, Email: #{user.email}, Tipo: #{user.tipo_usuario}"
      puts "Password digest presente: #{user.encrypted_password.present?}"
      puts "---"
    end
    
    # Testar autenticação
    puts "\nTestando autenticação..."
    user = Usuario.find_by(email: "admin@example.com")
    if user
      puts "Usuário admin encontrado"
      puts "Senha válida para 'password': #{user.valid_password?('password')}"
    else
      puts "Usuário admin não encontrado"
    end
  end
end
