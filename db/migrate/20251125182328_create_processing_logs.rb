class CreateProcessingLogs < ActiveRecord::Migration[8.1]
  def change
    create_table :processing_logs do |t|
      t.references :email_message, null: false, foreign_key: true
      t.integer :status, null: false, default: 0
      t.jsonb :data, null: false, default: {}
      t.text :error

      t.timestamps
    end

    add_index :processing_logs, :status
  end
end
