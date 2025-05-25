class CreateUsuariosViagems < ActiveRecord::Migration[8.0]
  def change
    create_table :usuarios_viagems do |t|
      t.references :usuario, null: false, foreign_key: true
      t.references :viagem, null: false, foreign_key: true
      t.string :papel
      t.datetime :data_entrada
      t.datetime :data_saida

      t.timestamps
    end
  end
end
