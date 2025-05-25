class CreateRota < ActiveRecord::Migration[8.0]
  def change
    create_table :rota do |t|
      t.string :nome_rota

      t.timestamps
    end
  end
end
