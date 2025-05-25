class CreateMesas < ActiveRecord::Migration[8.0]
  def change
    create_table :mesas do |t|
      t.integer :numero_mesa
      t.references :ponto, null: false, foreign_key: true
      t.string :localizacao
      t.string :status
      t.string :notas

      t.timestamps
    end
  end
end
