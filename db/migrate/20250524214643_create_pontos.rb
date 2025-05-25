class CreatePontos < ActiveRecord::Migration[8.0]
  def change
    create_table :pontos do |t|
      t.string :nome_cliente
      t.string :cpf_cnpj
      t.string :endereco
      t.string :telefone
      t.decimal :quantia_esperada, precision: 10, scale: 2
      t.string :status
      t.string :notas
      t.decimal :latitude, precision: 10, scale: 7
      t.decimal :longitude, precision: 10, scale: 7

      t.timestamps
    end
  end
end
