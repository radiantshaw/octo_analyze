class CreateIssues < ActiveRecord::Migration[8.0]
  def change
    create_table :issues do |t|
      t.string :repo
      t.string :title
      t.text :body
      t.string :url

      t.timestamps
    end

    add_index :issues, :repo
  end
end
