class CreateCustomers < ActiveRecord::Migration[8.1]
  def change
    create_table :customers do |t|
      t.string :name, null: false
      t.string :email, null: true
      t.string :phone, null: true
      t.string :product_code, null: false
      t.string :subject, null: false

      t.timestamps
    end

    add_index :customers, :email, unique: true
  end
end
