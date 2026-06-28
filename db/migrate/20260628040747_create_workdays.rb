class CreateWorkdays < ActiveRecord::Migration[8.1]
  def change
    create_table :workdays do |t|
      t.datetime :checkin
      t.datetime :checkout
      t.float :overtime
      t.datetime :date
      t.string :healthcheck
      t.references :worker, null: false, foreign_key: true

      t.timestamps
    end
  end
end
