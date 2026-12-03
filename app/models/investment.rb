class Investment < ApplicationRecord
  MIN_AMOUNT_CENTS = 50_000
  MIN_AMOUNT = MIN_AMOUNT_CENTS / 100

  belongs_to :campaign
  belongs_to :investor

  validates :amount_cents, numericality: { greater_than_or_equal_to: MIN_AMOUNT_CENTS, only_integer: true }
  validates :idempotency_key, presence: true, uniqueness: true
  validate :campaign_is_open_for_investment
  validate :amount_does_not_exceed_remaining

  # Form posts pesos; persistence uses integer cents.
  def amount
    return if amount_cents.nil?

    BigDecimal(amount_cents) / 100
  end

  def amount=(value)
    self.amount_cents =
      if value.blank?
        nil
      else
        (BigDecimal(value.to_s) * 100).round
      end
  end

  private

  def campaign_is_open_for_investment
    return if campaign.blank?
    return if campaign.status == "open" && campaign.remaining_cents_for(self).positive?

    errors.add(:base, "This campaign is no longer open for investment")
  end

  def amount_does_not_exceed_remaining
    return if campaign.blank? || amount_cents.blank?

    remaining = campaign.remaining_cents_for(self)
    return if amount_cents <= remaining

    remaining_pesos = (BigDecimal(remaining) / 100).to_s("F")
    errors.add(:amount, "exceeds the remaining goal (#{remaining_pesos} MXN left)")
  end
end
