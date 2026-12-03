class Campaign < ApplicationRecord
  PRODUCTS = %w[DEUDA COPROPIEDAD].freeze
  STATUSES = %w[open funded closed].freeze

  has_many :investments, dependent: :destroy

  validates :name, presence: true
  validates :product, inclusion: { in: PRODUCTS }
  validates :goal_cents, numericality: { greater_than: 0, only_integer: true }
  validates :annual_rate_bps, numericality: { greater_than_or_equal_to: 0 }
  validates :term_months, numericality: { greater_than: 0 }
  validates :status, inclusion: { in: STATUSES }
  validates :closes_on, presence: true

  def raised_cents
    investments.sum(:amount_cents)
  end

  def remaining_cents
    remaining_cents_for(Investment.new)
  end

  def remaining_cents_for(investment)
    others = investments
    others = others.where.not(id: investment.id) if investment.persisted?
    [goal_cents - others.sum(:amount_cents), 0].max
  end

  def open_for_investment?
    status == "open" && remaining_cents.positive?
  end

  def progress_pct
    return 0 if goal_cents.zero?

    [((BigDecimal(raised_cents) * 100) / goal_cents).round, 100].min
  end

  def projected_return_cents(amount_cents)
    (BigDecimal(amount_cents) * annual_rate_bps / 10_000 * term_months / 12).round
  end

  def funded?
    raised_cents >= goal_cents
  end

  def refresh_status!
    update!(status: "funded") if funded? && status == "open"
  end
end
