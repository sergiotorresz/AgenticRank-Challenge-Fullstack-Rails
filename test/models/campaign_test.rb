require "test_helper"

class CampaignTest < ActiveSupport::TestCase
  test "raised_cents sums its investments in SQL cents" do
    campaign = campaigns(:torre)

    assert_equal 4_000_000, campaign.raised_cents
  end

  test "progress_pct is capped at 100" do
    campaign = campaigns(:roma)

    assert_equal 100, campaign.progress_pct
  end

  test "remaining_cents never goes below zero" do
    campaign = campaigns(:roma)

    assert_equal 0, campaign.remaining_cents
    assert_not campaign.open_for_investment?
  end
end
