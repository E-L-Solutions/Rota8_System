class CreateDespesas < ActiveRecord::Migration[8.0]
  def change
    create_table :despesas do |t|
      t.references :viagem, null: false, foreign_key: true
      t.string :tipo
      t.decimal :valor, precision: 10, scale: 2
      t.datetime :data_despesa
      t.string :notas

      t.timestamps
    end
  end
end
