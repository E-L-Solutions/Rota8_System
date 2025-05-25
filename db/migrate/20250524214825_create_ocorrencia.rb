class CreateOcorrencia < ActiveRecord::Migration[8.0]
  def change
    create_table :ocorrencia do |t|
      t.references :viagem, null: false, foreign_key: true
      t.string :tipo
      t.datetime :hora_ocorrencia
      t.string :descricao
      t.string :caminho_anexo

      t.timestamps
    end
  end
end
