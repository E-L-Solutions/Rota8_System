# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.0].define(version: 2025_05_31_220803) do
  create_table "checkins", force: :cascade do |t|
    t.integer "viagem_id", null: false
    t.integer "ponto_id", null: false
    t.datetime "hora_checkin"
    t.datetime "hora_checkout"
    t.decimal "quantia_coletada", precision: 10, scale: 2
    t.string "forma_pagamento"
    t.string "notas"
    t.string "caminho_recibo"
    t.string "status"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["ponto_id"], name: "index_checkins_on_ponto_id"
    t.index ["viagem_id"], name: "index_checkins_on_viagem_id"
  end

  create_table "despesas", force: :cascade do |t|
    t.integer "viagem_id", null: false
    t.string "tipo"
    t.decimal "valor", precision: 10, scale: 2
    t.datetime "data_despesa"
    t.string "notas"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["viagem_id"], name: "index_despesas_on_viagem_id"
  end

  create_table "mesas", force: :cascade do |t|
    t.integer "numero_mesa"
    t.integer "ponto_id", null: false
    t.string "localizacao"
    t.string "status"
    t.string "notas"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "situacao"
    t.index ["ponto_id"], name: "index_mesas_on_ponto_id"
  end

  create_table "ocorrencias", force: :cascade do |t|
    t.integer "viagem_id", null: false
    t.datetime "hora_ocorrencia"
    t.string "descricao"
    t.string "caminho_anexo"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "tipo", default: 0
    t.index ["viagem_id"], name: "index_ocorrencias_on_viagem_id"
  end

  create_table "pontos", force: :cascade do |t|
    t.string "nome_cliente"
    t.string "cpf_cnpj"
    t.string "endereco"
    t.string "telefone"
    t.decimal "quantia_esperada", precision: 10, scale: 2
    t.string "status"
    t.string "notas"
    t.decimal "latitude", precision: 10, scale: 7
    t.decimal "longitude", precision: 10, scale: 7
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "pontos_rotas", force: :cascade do |t|
    t.integer "rota_id", null: false
    t.integer "ponto_id", null: false
    t.integer "sequencia"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["ponto_id"], name: "index_pontos_rotas_on_ponto_id"
    t.index ["rota_id"], name: "index_pontos_rotas_on_rota_id"
  end

  create_table "rotas", force: :cascade do |t|
    t.string "nome_rota"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "usuarios", force: :cascade do |t|
    t.string "email"
    t.string "senha_hash"
    t.string "nome"
    t.string "tipo_usuario"
    t.string "status"
    t.datetime "criado_em"
    t.datetime "atualizado_em"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "encrypted_password", default: "", null: false
    t.string "reset_password_token"
    t.datetime "reset_password_sent_at"
    t.datetime "remember_created_at"
    t.index ["reset_password_token"], name: "index_usuarios_on_reset_password_token", unique: true
  end

  create_table "usuarios_viagens", force: :cascade do |t|
    t.integer "usuario_id", null: false
    t.integer "viagem_id", null: false
    t.string "papel"
    t.datetime "data_entrada"
    t.datetime "data_saida"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["usuario_id"], name: "index_usuarios_viagens_on_usuario_id"
    t.index ["viagem_id"], name: "index_usuarios_viagens_on_viagem_id"
  end

  create_table "viagens", force: :cascade do |t|
    t.integer "rota_id", null: false
    t.datetime "data_inicio"
    t.string "status"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["rota_id"], name: "index_viagens_on_rota_id"
  end

  add_foreign_key "checkins", "pontos"
  add_foreign_key "checkins", "viagens", column: "viagem_id"
  add_foreign_key "despesas", "viagens", column: "viagem_id"
  add_foreign_key "mesas", "pontos"
  add_foreign_key "ocorrencias", "viagens", column: "viagem_id"
  add_foreign_key "pontos_rotas", "pontos"
  add_foreign_key "pontos_rotas", "rotas"
  add_foreign_key "usuarios_viagens", "usuarios"
  add_foreign_key "usuarios_viagens", "viagens", column: "viagem_id"
  add_foreign_key "viagens", "rotas"
end
