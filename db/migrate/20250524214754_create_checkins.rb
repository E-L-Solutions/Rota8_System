class CreateCheckins < ActiveRecord::Migration[8.0]
  def change
    create_table :checkins do |t|
      t.references :viagem, null: false, foreign_key: true
      t.references :ponto, null: false, foreign_key: true
      t.datetime :hora_checkin
      t.datetime :hora_checkout
      t.decimal :quantia_coletada, precision: 10, scale: 2
      t.string :forma_pagamento
      t.string :notas
      t.string :caminho_recibo
      t.string :status

      t.timestamps
    end
  end
end
