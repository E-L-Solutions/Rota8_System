class FixTableNamesConsistency < ActiveRecord::Migration[8.0]
  def up
    # Renomear tabelas para plural conforme convenção Rails
    rename_table :rota, :rotas if table_exists?(:rota)
    rename_table :ocorrencia, :ocorrencias if table_exists?(:ocorrencia)
    rename_table :viagems, :viagens if table_exists?(:viagems)
    rename_table :usuarios_viagems, :usuarios_viagens if table_exists?(:usuarios_viagems)
    rename_table :pontos_rota, :pontos_rotas if table_exists?(:pontos_rota)
    
    # Atualizar foreign keys se necessário
    if foreign_key_exists?(:viagens, :rota)
      remove_foreign_key :viagens, :rota
      add_foreign_key :viagens, :rotas
    end
    
    if foreign_key_exists?(:pontos_rotas, :rota)
      remove_foreign_key :pontos_rotas, :rota
      add_foreign_key :pontos_rotas, :rotas
    end
    
    if foreign_key_exists?(:checkins, :viagems)
      remove_foreign_key :checkins, :viagems
      add_foreign_key :checkins, :viagens
    end
    
    if foreign_key_exists?(:despesas, :viagems)
      remove_foreign_key :despesas, :viagems
      add_foreign_key :despesas, :viagens
    end
    
    if foreign_key_exists?(:ocorrencias, :viagems)
      remove_foreign_key :ocorrencias, :viagems
      add_foreign_key :ocorrencias, :viagens
    end
    
    if foreign_key_exists?(:usuarios_viagens, :viagems)
      remove_foreign_key :usuarios_viagens, :viagems
      add_foreign_key :usuarios_viagens, :viagens
    end
  end

  def down
    # Reverter as mudanças se necessário
    rename_table :rotas, :rota if table_exists?(:rotas)
    rename_table :ocorrencias, :ocorrencia if table_exists?(:ocorrencias)
    rename_table :viagens, :viagems if table_exists?(:viagens)
    rename_table :usuarios_viagens, :usuarios_viagems if table_exists?(:usuarios_viagens)
    rename_table :pontos_rotas, :pontos_rota if table_exists?(:pontos_rotas)
  end
end
