json.extract! checkin, :id, :forma_pagamento, :quantia_coletada, :status, :ponto_id, :viagem_id, :created_at, :updated_at
json.url checkin_url(checkin, format: :json)
