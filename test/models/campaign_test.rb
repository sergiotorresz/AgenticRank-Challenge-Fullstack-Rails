require "test_helper"

class CampaignTest < ActiveSupport::TestCase
  test "raised sums its investments" do
    campaign = campaigns(:torre)

    assert_equal 40_000.0, campaign.raised
  end

  test "progress_pct is capped at 100" do
    campaign = campaigns(:roma)

    assert_equal 100, campaign.progress_pct
  end

  test "recent_investments returns the ten newest, newest first" do
    campaign = campaigns(:torre)
    created = 11.times.map do |i|
      campaign.investments.create!(investor: investors(:ana), amount: 500, idempotency_key: "recent-#{i}")
    end

    assert_equal created.last(10).reverse, campaign.recent_investments.to_a
  end
end
