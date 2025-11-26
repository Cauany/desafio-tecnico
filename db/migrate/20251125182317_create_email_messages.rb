class CreateEmailMessages < ActiveRecord::Migration[8.1]
  def change
    create_table :email_messages do |t|
      t.string :sender, null: false
      t.string :subject
      t.integer :status, null: false, default: 0
      t.text :failure_reason
      t.datetime :processed_at
      t.jsonb :raw_metadata, null: false, default: {}
      t.references :customer, null: true, foreign_key: true

      t.timestamps
    end

    add_index :email_messages, :status
  end
end
