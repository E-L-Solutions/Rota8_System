# Limpar dados existentes
puts "Limpando dados existentes..."
UsuarioViagem.destroy_all
Checkin.destroy_all
Despesa.destroy_all
Ocorrencia.destroy_all
Mesa.destroy_all
PontoRota.destroy_all
Viagem.destroy_all
Ponto.destroy_all
Rota.destroy_all
Usuario.destroy_all

# Criar usuários de teste
puts "Criando usuários de teste..."

# Admin
admin = Usuario.create!(
  nome: "Administrador",
  email: "admin@dev.com",
  password: 123456,
  password_confirmation: 123456,
  tipo_usuario: "admin",
  status: "active"
)

# Funcionário
funcionario = Usuario.create!(
  nome: "João Silva",
  email: "employee@example.com",
  password: "password",
  password_confirmation: "password",
  tipo_usuario: "employee",
  status: "active"
)

# Motorista
motorista = Usuario.create!(
  nome: "Carlos Santos",
  email: "driver@example.com",
  password: "password",
  password_confirmation: "password",
  tipo_usuario: "driver",
  status: "active"
)

puts "Criando pontos de exemplo..."

# Pontos
ponto1 = Ponto.create!(
  nome: "Terminal Rodoviário",
  endereco: "Av. Principal, 123",
  cidade: "São Paulo",
  estado: "SP",
  latitude: -23.550520,
  longitude: -46.633308,
  status: "active"
)

ponto2 = Ponto.create!(
  nome: "Shopping Center",
  endereco: "Rua das Flores, 456",
  cidade: "Rio de Janeiro",
  estado: "RJ",
  latitude: -22.906847,
  longitude: -43.172896,
  status: "active"
)

ponto3 = Ponto.create!(
  nome: "Aeroporto Internacional",
  endereco: "Rod. dos Bandeirantes, km 23",
  cidade: "Guarulhos",
  estado: "SP",
  latitude: -23.432075,
  longitude: -46.469511,
  status: "active"
)

puts "Criando mesas de exemplo..."

# Mesas
Mesa.create!(
  ponto: ponto1,
  numero: 1,
  capacidade: 4,
  status: "available"
)

Mesa.create!(
  ponto: ponto1,
  numero: 2,
  capacidade: 6,
  status: "occupied"
)

Mesa.create!(
  ponto: ponto2,
  numero: 1,
  capacidade: 4,
  status: "available"
)

puts "Criando rotas de exemplo..."

# Rotas
rota1 = Rota.create!(
  nome: "Rota São Paulo - Rio",
  descricao: "Rota principal conectando São Paulo ao Rio de Janeiro",
  status: "active"
)

rota2 = Rota.create!(
  nome: "Rota Aeroporto",
  descricao: "Rota de conexão com o aeroporto",
  status: "active"
)

# Associar pontos às rotas
PontoRota.create!(ponto: ponto1, rota: rota1, ordem: 1)
PontoRota.create!(ponto: ponto2, rota: rota1, ordem: 2)
PontoRota.create!(ponto: ponto1, rota: rota2, ordem: 1)
PontoRota.create!(ponto: ponto3, rota: rota2, ordem: 2)

puts "Criando viagens de exemplo..."

# Viagens
viagem1 = Viagem.create!(
  rota: rota1,
  data_inicio: Date.current,
  data_fim: Date.current + 1.day,
  status: "active",
  observacoes: "Viagem regular programada"
)

viagem2 = Viagem.create!(
  rota: rota2,
  data_inicio: Date.current + 2.days,
  data_fim: Date.current + 3.days,
  status: "scheduled",
  observacoes: "Viagem especial para o aeroporto"
)

# Associar usuários às viagens
UsuarioViagem.create!(usuario: motorista, viagem: viagem1, papel: "driver")
UsuarioViagem.create!(usuario: funcionario, viagem: viagem1, papel: "assistant")
UsuarioViagem.create!(usuario: motorista, viagem: viagem2, papel: "driver")

puts "Criando check-ins de exemplo..."

# Check-ins
Checkin.create!(
  viagem: viagem1,
  ponto: ponto1,
  data_checkin: Time.current,
  observacoes: "Check-in inicial da viagem"
)

puts "Criando despesas de exemplo..."

# Despesas
Despesa.create!(
  viagem: viagem1,
  tipo: "combustivel",
  valor: 150.00,
  descricao: "Abastecimento no posto Shell",
  data_despesa: Date.current
)

Despesa.create!(
  viagem: viagem1,
  tipo: "pedagio",
  valor: 25.50,
  descricao: "Pedágio da rodovia",
  data_despesa: Date.current
)

puts "Criando ocorrências de exemplo..."

# Ocorrências
Ocorrencia.create!(
  viagem: viagem1,
  tipo: "manutencao",
  descricao: "Troca de pneu durante a viagem",
  data_ocorrencia: Time.current,
  status: "resolved"
)

puts "Seeds criados com sucesso!"
puts ""
puts "Usuários criados:"
puts "- Admin: admin@dev.com / 123456"
puts "- Funcionário: employee@example.com / password"
puts "- Motorista: driver@example.com / password"
puts ""
puts "Execute 'docker-compose exec web rails db:seed' para popular o banco de dados."
