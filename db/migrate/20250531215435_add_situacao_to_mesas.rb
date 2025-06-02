class AddSituacaoToMesas < ActiveRecord::Migration[7.0]
  def change
    unless column_exists?(:mesas, :situacao)
      add_column :mesas, :situacao, :integer, default: 0
    end
    
    # Atualizar registros existentes para ter situacao padrão
    Mesa.where(situacao: nil).update_all(situacao: 0)
  end
end