class CreateRegistrations < ActiveRecord::Migration[7.1]
  def change
    create_table :registrations do |t|
      t.string :first_name, null: false
      t.string :last_name, null: false
      t.integer :age, null: false
      t.string :phone_number, null: false
      t.string :email, null: false
      t.references :event, null: false, foreign_key: true

      t.timestamps
    end

    add_index :registrations, [ :event_id, :email ], unique: true
  end
end
