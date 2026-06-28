class CreateWorkers < ActiveRecord::Migration[8.1]
  def change
    create_table :workers do |t|
      t.boolean :active
      t.string :company
      t.string :name

      t.timestamps
    end
  end
end
