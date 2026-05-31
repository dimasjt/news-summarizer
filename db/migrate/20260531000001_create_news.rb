class CreateNews < ActiveRecord::Migration[8.1]
  def change
    create_table :news do |t|
      t.string :url, null: false
      t.string :host
      t.text :parsed_content
      t.text :summarize
      t.text :raw_response
      t.string :language
      t.string :sentiment
      t.text :topics
      t.string :status, default: "pending", null: false

      t.timestamps
    end

    add_index :news, :status
    add_index :news, :created_at
  end
end
