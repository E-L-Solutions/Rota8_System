json.extract! despesa, :id, :tipo, :valor, :descricao, :data, :viagem_id, :usuario_id, :created_at, :updated_at
json.url despesa_url(despesa, format: :json)
