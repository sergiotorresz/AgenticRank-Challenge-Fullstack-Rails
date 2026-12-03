class InvestmentsController < ApplicationController
  def create
    @campaign = Campaign.find(params[:campaign_id])
    key = investment_params[:idempotency_key]
    @investment = Investment.find_by(idempotency_key: key)

    if @investment
      render_success
    else
      @investment = @campaign.investments.build(investment_params.merge(investor: Current.investor))

      if @investment.save
        render_success
      else
        render_failure
      end
    end
  rescue ActiveRecord::RecordNotUnique
    @investment = Investment.find_by!(idempotency_key: key)
    render_success
  end

  private

  def investment_params
    params.require(:investment).permit(:amount, :idempotency_key)
  end

  def render_success
    @campaign.refresh_status!
    @recent_investments = @campaign.investments.order(created_at: :desc).limit(10)

    respond_to do |format|
      format.turbo_stream do
        flash.now[:notice] = success_message
        render :create
      end
      format.html { redirect_to @campaign, notice: success_message }
    end
  end

  def render_failure
    @recent_investments = @campaign.investments.order(created_at: :desc).limit(10)
    flash.now[:alert] = alert_message

    respond_to do |format|
      format.turbo_stream { render :create, status: :unprocessable_entity }
      format.html { render "campaigns/show", status: :unprocessable_entity }
    end
  end

  def success_message
    "Investment of #{helpers.format_money(@investment.amount_cents)} recorded successfully."
  end

  def alert_message
    @investment.errors.full_messages.to_sentence.presence || "Could not create the investment."
  end
end
