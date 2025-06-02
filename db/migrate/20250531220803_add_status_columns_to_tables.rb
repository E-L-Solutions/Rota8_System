# db/migrate/[timestamp]_add_status_columns_to_tables.rb
class AddStatusColumnsToTables < ActiveRecord::Migration[7.0]
  def change
    # Adicionar status para viagens se não existir
    add_column :viagens, :status, :integer, default: 0 unless column_exists?(:viagens, :status)
    
    # Adicionar situacao para mesas se não existir  
    add_column :mesas, :situacao, :integer, default: 0 unless column_exists?(:mesas, :situacao)
    
    # Adicionar status para pontos se não existir
    add_column :pontos, :status, :integer, default: 0 unless column_exists?(:pontos, :status)
    
    # Adicionar status e forma_pagamento para checkins se não existirem
    add_column :checkins, :status, :integer, default: 0 unless column_exists?(:checkins, :status)
    add_column :checkins, :forma_pagamento, :integer, default: 0 unless column_exists?(:checkins, :forma_pagamento)
    
    # Modificar tipo em ocorrencias para integer se for string
    if column_exists?(:ocorrencias, :tipo) && columns(:ocorrencias).find { |c| c.name == 'tipo' }.type == :string
      remove_column :ocorrencias, :tipo
      add_column :ocorrencias, :tipo, :integer, default: 0
    elsif !column_exists?(:ocorrencias, :tipo)
      add_column :ocorrencias, :tipo, :integer, default: 0
    end
  end
end