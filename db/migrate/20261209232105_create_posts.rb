class CreatePosts < ActiveRecord::Migration[8.1]
  def change
    create_table :posts do |t|
      t.belongs_to :jam_command
      t.string :title, null: false
      t.text :summary, null: false
      t.text :body, null: false
      t.string :status, default: "Draft"

      t.timestamps
    end
  end
end
