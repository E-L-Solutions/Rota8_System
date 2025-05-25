class CreateViagems < ActiveRecord::Migration[8.0]
  def change
    create_table :viagems do |t|
      t.references :rota, null: false, foreign_key: true
      t.datetime :data_inicio
      t.string :status

      t.timestamps
    end
  end
end
