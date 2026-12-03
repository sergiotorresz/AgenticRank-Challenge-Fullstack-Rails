class StoreMoneyAsCentsAndUniqueIdempotency < ActiveRecord::Migration[7.1]
  def up
    add_column :campaigns, :goal_cents, :bigint
    add_column :investments, :amount_cents, :bigint

    execute <<~SQL.squish
      UPDATE campaigns SET goal_cents = ROUND(goal * 100)::bigint
    SQL
    execute <<~SQL.squish
      UPDATE investments SET amount_cents = ROUND(amount * 100)::bigint
    SQL

    change_column_null :campaigns, :goal_cents, false
    change_column_null :investments, :amount_cents, false

    remove_column :campaigns, :goal
    remove_column :investments, :amount

    # Collapse duplicates created before idempotency was enforced.
    execute <<~SQL.squish
      DELETE FROM investments
      WHERE id IN (
        SELECT id FROM (
          SELECT id,
                 ROW_NUMBER() OVER (
                   PARTITION BY idempotency_key
                   ORDER BY created_at ASC, id ASC
                 ) AS rn
          FROM investments
        ) ranked
        WHERE rn > 1
      )
    SQL

    remove_index :investments, :idempotency_key
    add_index :investments, :idempotency_key, unique: true
  end

  def down
    add_column :campaigns, :goal, :float
    add_column :investments, :amount, :float

    execute <<~SQL.squish
      UPDATE campaigns SET goal = goal_cents / 100.0
    SQL
    execute <<~SQL.squish
      UPDATE investments SET amount = amount_cents / 100.0
    SQL

    change_column_null :campaigns, :goal, false
    change_column_null :investments, :amount, false

    remove_column :campaigns, :goal_cents
    remove_column :investments, :amount_cents

    remove_index :investments, :idempotency_key
    add_index :investments, :idempotency_key
  end
end
