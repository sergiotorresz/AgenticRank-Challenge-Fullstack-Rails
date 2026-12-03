require "test_helper"

class InvestmentTest < ActiveSupport::TestCase
  test "valid investment saves" do
    investment = Investment.new(
      campaign: campaigns(:torre),
      investor: investors(:ana),
      amount: 500,
      idempotency_key: SecureRandom.uuid
    )

    assert investment.save
    assert_equal 50_000, investment.amount_cents
  end

  test "rejects amount below the minimum" do
    investment = Investment.new(
      campaign: campaigns(:torre),
      investor: investors(:ana),
      amount: 100,
      idempotency_key: SecureRandom.uuid
    )

    assert_not investment.valid?
    assert_includes investment.errors[:amount_cents], "must be greater than or equal to 50000"
  end

  test "idempotency_key must be unique" do
    existing = investments(:torre_ana)
    duplicate = Investment.new(
      campaign: campaigns(:torre),
      investor: investors(:luis),
      amount: 500,
      idempotency_key: existing.idempotency_key
    )

    assert_not duplicate.valid?
  end
end
