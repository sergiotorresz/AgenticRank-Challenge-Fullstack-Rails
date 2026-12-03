require "test_helper"

class InvestmentsControllerTest < ActionDispatch::IntegrationTest
  test "valid investment responds with a turbo stream" do
    campaign = campaigns(:torre)

    assert_difference "Investment.count", 1 do
      post campaign_investments_path(campaign),
           params: { investment: { amount: 600, idempotency_key: SecureRandom.uuid } },
           as: :turbo_stream
    end

    assert_equal Mime[:turbo_stream].to_s, @response.media_type
    assert_match(/flash-notice/, @response.body)
    assert_match(/recorded successfully/, @response.body)
    assert_match(/progress_campaign_#{campaign.id}/, @response.body)
    assert_match(/recent_investments/, @response.body)
  end

  test "creating an investment increments the count" do
    campaign = campaigns(:torre)

    assert_difference "Investment.count", 1 do
      post campaign_investments_path(campaign),
           params: { investment: { amount: 750, idempotency_key: SecureRandom.uuid } }
    end

    assert_redirected_to campaign_path(campaign)
    follow_redirect!
    assert_match(/recorded successfully/, @response.body)
  end

  test "invalid investment responds with an alert" do
    campaign = campaigns(:torre)

    assert_no_difference "Investment.count" do
      post campaign_investments_path(campaign),
           params: { investment: { amount: 100, idempotency_key: SecureRandom.uuid } },
           as: :turbo_stream
    end

    assert_response :unprocessable_entity
    assert_match(/flash-alert/, @response.body)
    assert_match(/investment_form/, @response.body)
  end

  test "duplicate idempotency_key does not create a second investment" do
    campaign = campaigns(:torre)
    key = SecureRandom.uuid

    assert_difference "Investment.count", 1 do
      post campaign_investments_path(campaign),
           params: { investment: { amount: 600, idempotency_key: key } },
           as: :turbo_stream
    end

    assert_no_difference "Investment.count" do
      post campaign_investments_path(campaign),
           params: { investment: { amount: 600, idempotency_key: key } },
           as: :turbo_stream
    end

    assert_response :success
    assert_match(/flash-notice/, @response.body)
  end

  test "investment above remaining goal is rejected" do
    campaign = campaigns(:torre)
    too_much = (campaign.remaining_cents / 100) + 1

    assert_no_difference "Investment.count" do
      post campaign_investments_path(campaign),
           params: { investment: { amount: too_much, idempotency_key: SecureRandom.uuid } },
           as: :turbo_stream
    end

    assert_response :unprocessable_entity
    assert_match(/flash-alert/, @response.body)
    assert_match(/remaining goal/, @response.body)
  end
end
