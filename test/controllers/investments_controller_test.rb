require "test_helper"

class InvestmentsControllerTest < ActionDispatch::IntegrationTest
  test "valid investment responds with a turbo stream" do
    campaign = campaigns(:torre)

    assert_difference "Investment.count", 1 do
      invest_via_turbo_stream(campaign, 600)
    end

    assert_equal Mime[:turbo_stream].to_s, @response.media_type
  end

  test "every turbo stream targets an element that exists on the campaign page" do
    campaign = campaigns(:torre)
    get campaign_path(campaign)
    page_ids = css_select("[id]").map { |element| element["id"] }

    invest_via_turbo_stream(campaign, 600)
    targets = css_select("turbo-stream").map { |stream| stream["target"] }

    assert_equal 2, targets.size
    assert_empty targets - page_ids
  end

  test "the turbo stream carries the new total and the new investment" do
    invest_via_turbo_stream(campaigns(:torre), 600)

    assert_includes @response.body, "$40,600.00 MXN raised"
    assert_includes @response.body, "$600.00 MXN"
  end

  test "the turbo stream keeps the recent investors list at ten rows" do
    campaign = campaigns(:torre)
    10.times do |i|
      campaign.investments.create!(investor: investors(:luis), amount: 500, idempotency_key: "older-#{i}")
    end

    invest_via_turbo_stream(campaign, 600)

    assert_equal 10, @response.body.scan("investment-row").size
  end

  test "creating an investment increments the count" do
    campaign = campaigns(:torre)

    assert_difference "Investment.count", 1 do
      post campaign_investments_path(campaign),
           params: { investment: { amount: 750, idempotency_key: SecureRandom.uuid } }
    end

    assert_redirected_to campaign_path(campaign)
  end

  private

  def invest_via_turbo_stream(campaign, amount)
    post campaign_investments_path(campaign),
         params: { investment: { amount: amount, idempotency_key: SecureRandom.uuid } },
         as: :turbo_stream
  end
end
