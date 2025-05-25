class CreateUsuarios < ActiveRecord::Migration[8.0]
  def change
    create_table :usuarios do |t|
      t.string :email
      t.string :senha_hash
      t.string :nome
      t.string :tipo_usuario
      t.string :status
      t.datetime :criado_em
      t.datetime :atualizado_em

      t.timestamps
    end
  end
end
