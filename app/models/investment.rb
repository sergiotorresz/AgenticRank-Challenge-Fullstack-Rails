class Investment < ApplicationRecord
  MIN_AMOUNT_CENTS = 50_000
  MIN_AMOUNT = MIN_AMOUNT_CENTS / 100

  belongs_to :campaign
  belongs_to :investor

  validates :amount_cents, numericality: { greater_than_or_equal_to: MIN_AMOUNT_CENTS, only_integer: true }
  validates :idempotency_key, presence: true, uniqueness: true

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
end
