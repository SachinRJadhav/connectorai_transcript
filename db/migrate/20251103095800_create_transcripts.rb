class CreateTranscripts < ActiveRecord::Migration[8.0]
  def change
    create_table :transcripts do |t|
      t.text :content
      t.text :summary
      t.string :language
      t.integer :duration_ms
      t.string :status

      t.timestamps
    end
  end
end
