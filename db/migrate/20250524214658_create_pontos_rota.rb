class CreatePontosRota < ActiveRecord::Migration[8.0]
  def change
    create_table :pontos_rota do |t|
      t.references :rota, null: false, foreign_key: true
      t.references :ponto, null: false, foreign_key: true
      t.integer :sequencia

      t.timestamps
    end
  end
end
