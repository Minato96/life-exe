class_name Money
extends RefCounted

## Display-only formatting. Never used to calculate gameplay values; those are
## integer paise in GameState/EconomyService.


static func format(paise: int, currency: String = "INR", rates: Dictionary = {}) -> String:
	var sign := "-" if paise < 0 else ""
	var inr_value := absf(float(paise)) / 100.0
	var symbol := "₹"
	var value := inr_value
	if currency == "USD":
		symbol = "$"
		value = inr_value * float(rates.get("USD", 0.012))
	elif currency == "EUR":
		symbol = "€"
		value = inr_value * float(rates.get("EUR", 0.011))
	if currency == "INR":
		if inr_value >= 10000000.0:
			return "%s₹%.2fCr" % [sign, inr_value / 10000000.0]
		if inr_value >= 100000.0:
			return "%s₹%.2fL" % [sign, inr_value / 100000.0]
		if inr_value >= 1000.0:
			return "%s₹%s" % [sign, _group_indian(int(roundf(inr_value)))]
		if is_equal_approx(inr_value, roundf(inr_value)):
			return "%s₹%s" % [sign, _group_indian(int(roundf(inr_value)))]
		return "%s₹%.2f" % [sign, inr_value]
	if value >= 1000000000.0:
		return "%s%s%.2fB" % [sign, symbol, value / 1000000000.0]
	if value >= 1000000.0:
		return "%s%s%.2fM" % [sign, symbol, value / 1000000.0]
	if value >= 1000.0:
		return "%s%s%.1fK" % [sign, symbol, value / 1000.0]
	return "%s%s%.2f" % [sign, symbol, value]


static func full(paise: int, currency: String = "INR", rates: Dictionary = {}) -> String:
	var sign := "-" if paise < 0 else ""
	var inr_value := absf(float(paise)) / 100.0
	var symbol := "₹"
	var value := inr_value
	var decimals := 2
	if currency == "USD":
		symbol = "$"
		value = inr_value * float(rates.get("USD", 0.012))
	elif currency == "EUR":
		symbol = "€"
		value = inr_value * float(rates.get("EUR", 0.011))
	if currency == "INR":
		var rupees := int(roundf(inr_value))
		return "%s₹%s" % [sign, _group_indian(rupees)]
	return "%s%s%s" % [sign, symbol, _group_number(value, decimals)]


static func compact_energy(milli: int) -> String:
	return str(int(roundf(float(milli) / 1000.0)))


static func days_label(days: float) -> String:
	if days >= 365.0:
		return "%.1f years" % (days / 365.0)
	if days >= 30.0:
		return "%.1f months" % (days / 30.0)
	if days >= 1.0:
		return "%.0f days" % days
	return "less than a day"


static func _group_indian(value: int) -> String:
	var digits := str(value)
	if digits.length() <= 3:
		return digits
	var last3 := digits.substr(digits.length() - 3)
	var rest := digits.substr(0, digits.length() - 3)
	var parts: Array[String] = []
	while rest.length() > 2:
		parts.push_front(rest.substr(rest.length() - 2))
		rest = rest.substr(0, rest.length() - 2)
	if not rest.is_empty():
		parts.push_front(rest)
	parts.append(last3)
	return ",".join(parts)


static func _group_number(value: float, _decimals: int) -> String:
	var whole := int(value)
	var frac := int(roundf((value - whole) * 100.0))
	var digits := str(whole)
	var parts: Array[String] = []
	while digits.length() > 3:
		parts.push_front(digits.substr(digits.length() - 3))
		digits = digits.substr(0, digits.length() - 3)
	if not digits.is_empty():
		parts.push_front(digits)
	return ",".join(parts) + ".%02d" % frac
