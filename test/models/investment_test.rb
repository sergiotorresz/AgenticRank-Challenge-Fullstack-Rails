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

  test "rejects amount above the remaining goal" do
    campaign = campaigns(:torre)
    too_much = (campaign.remaining_cents / 100) + 1

    investment = Investment.new(
      campaign: campaign,
      investor: investors(:ana),
      amount: too_much,
      idempotency_key: SecureRandom.uuid
    )

    assert_not investment.valid?
    assert investment.errors[:amount].any? { |msg| msg.include?("remaining goal") }
  end

  test "rejects investment when campaign is already funded" do
    investment = Investment.new(
      campaign: campaigns(:roma),
      investor: investors(:luis),
      amount: 500,
      idempotency_key: SecureRandom.uuid
    )

    assert_not investment.valid?
    assert_includes investment.errors[:base], "This campaign is no longer open for investment"
  end
end
