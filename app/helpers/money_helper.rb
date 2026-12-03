module MoneyHelper
  # Formats an integer-cent amount as "$1,234.00 MXN".
  def format_money(cents)
    number_to_currency(BigDecimal(cents.to_i) / 100, unit: "$", precision: 2, format: "%u%n MXN")
  end
end
