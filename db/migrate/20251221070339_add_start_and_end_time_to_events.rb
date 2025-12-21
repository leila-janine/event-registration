class AddStartAndEndTimeToEvents < ActiveRecord::Migration[7.1]
  def up
    # Remove the old time column
    remove_column :events, :time
    
    # Add start_time and end_time without null constraint first
    add_column :events, :start_time, :time
    add_column :events, :end_time, :time
    
    # Set default values for existing records
    Event.reset_column_information
    Event.update_all("start_time = '09:00:00', end_time = '10:00:00'")
    
    # Now add the null constraint
    change_column_null :events, :start_time, false
    change_column_null :events, :end_time, false
    
    # Update the unique index
    remove_index :events, [:room_id, :date, :time] if index_exists?(:events, [:room_id, :date, :time])
    add_index :events, [:room_id, :date], name: 'index_events_on_room_and_date'
  end

  def down
    remove_column :events, :start_time
    remove_column :events, :end_time
    add_column :events, :time, :time, null: false
    
    remove_index :events, name: 'index_events_on_room_and_date' if index_exists?(:events, name: 'index_events_on_room_and_date')
    add_index :events, [:room_id, :date, :time]
  end
end