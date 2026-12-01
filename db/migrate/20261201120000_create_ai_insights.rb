class CreateAiInsights < ActiveRecord::Migration[8.1]
  def change
    create_table :ai_insights do |t|
      t.references :patient, null: false, foreign_key: true
      t.references :requested_by, null: false, foreign_key: { to_table: :users }
      t.string :kind, null: false
      t.integer :status, null: false, default: 0
      t.jsonb :content, null: false, default: {}
      t.string :prompt_version, null: false
      t.string :model
      t.string :input_digest, null: false
      t.text :error_message
      t.integer :provider_request_count, null: false, default: 0
      t.integer :input_tokens, null: false, default: 0
      t.integer :output_tokens, null: false, default: 0
      t.decimal :estimated_cost, precision: 10, scale: 6, null: false, default: 0
      t.timestamps
    end

    add_index :ai_insights, [:patient_id, :created_at]
    add_index :ai_insights, [:patient_id, :kind],
      unique: true,
      where: "status = 0",
      name: "index_ai_insights_pending_per_patient_kind"
    add_index :ai_insights, :status
  end
end
