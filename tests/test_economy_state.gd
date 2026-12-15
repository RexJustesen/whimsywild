extends RefCounted

const BRONZE: String = "bronze_marks"
const SILVER: String = "silver_marks"
const GOLD: String = "gold_marks"


func run() -> Dictionary:
	var failures: Array[String] = []
	var tests_run: int = 0
	tests_run += 1
	_test_new_economy_starts_at_zero(failures)
	tests_run += 1
	_test_grant_adds_exactly_the_reward(failures)
	tests_run += 1
	_test_invalid_grants_change_nothing(failures)
	tests_run += 1
	_test_spend_requires_funds_and_never_goes_negative(failures)
	tests_run += 1
	_test_load_data_is_exact_and_atomic(failures)
	tests_run += 1
	_test_to_data_round_trips_through_json(failures)
	tests_run += 1
	_test_balance_cannot_overflow(failures)
	tests_run += 1
	_test_each_tier_is_an_independent_balance(failures)
	tests_run += 1
	_test_tier_names_for_the_interface(failures)
	return {"tests_run": tests_run, "failures": failures}


func _zero_balances() -> Dictionary:
	return {"balances": {BRONZE: 0, SILVER: 0, GOLD: 0}}


func _with(bronze: Variant, silver: Variant = 0, gold: Variant = 0) -> Dictionary:
	return {"balances": {BRONZE: bronze, SILVER: silver, GOLD: gold}}


func _test_new_economy_starts_at_zero(failures: Array[String]) -> void:
	var economy: EconomyState = EconomyState.new()
	if economy.to_data() != _zero_balances():
		failures.append("economy: a new economy must start with a zero balance for every tier.")
	for currency: String in [BRONZE, SILVER, GOLD]:
		if economy.get_balance(currency) != 0:
			failures.append("economy: %s must start at zero." % currency)
	if economy.get_balance("unknown_currency") != 0:
		failures.append("economy: an unknown currency must read as zero rather than be created.")
	if EconomyState.DEFAULT_CURRENCY != BRONZE:
		failures.append("economy: the default (generator-cost) currency must be bronze marks.")


func _test_grant_adds_exactly_the_reward(failures: Array[String]) -> void:
	var economy: EconomyState = EconomyState.new()
	if not economy.grant(BRONZE, 4) or economy.get_balance(BRONZE) != 4:
		failures.append("economy: granting 4 bronze marks must give a balance of 4.")
	if not economy.grant(BRONZE, 1) or economy.get_balance(BRONZE) != 5:
		failures.append("economy: a second grant must add to the balance.")


func _test_invalid_grants_change_nothing(failures: Array[String]) -> void:
	var economy: EconomyState = EconomyState.new()
	economy.grant(BRONZE, 3)
	for attempt: Dictionary in [
		{"currency": BRONZE, "amount": 0},
		{"currency": BRONZE, "amount": -5},
		{"currency": "premium_gems", "amount": 5},
		{"currency": "whimsy_marks", "amount": 5}
	]:
		if economy.grant(str(attempt["currency"]), int(attempt["amount"])):
			failures.append("economy: grant %s must be rejected." % str(attempt))
		if economy.get_balance(BRONZE) != 3 or economy.error_message.is_empty():
			failures.append("economy: a rejected grant %s must report an error and leave the balance at 3." % str(attempt))


func _test_spend_requires_funds_and_never_goes_negative(failures: Array[String]) -> void:
	var economy: EconomyState = EconomyState.new()
	economy.grant(BRONZE, 2)
	if economy.spend(BRONZE, 3) or economy.get_balance(BRONZE) != 2:
		failures.append("economy: spending more than the balance must fail without changing it.")
	if economy.spend(BRONZE, -1) or economy.spend("premium_gems", 1):
		failures.append("economy: a negative cost or unknown currency must be rejected.")
	if not economy.spend(BRONZE, 2) or economy.get_balance(BRONZE) != 0:
		failures.append("economy: spending the exact balance must leave zero.")
	if not economy.spend(BRONZE, 0) or economy.get_balance(BRONZE) != 0:
		failures.append("economy: a zero cost must succeed without changing the balance.")
	if not economy.can_afford(BRONZE, 0) or economy.can_afford(BRONZE, 1):
		failures.append("economy: can_afford must reflect the balance.")


func _test_load_data_is_exact_and_atomic(failures: Array[String]) -> void:
	var economy: EconomyState = EconomyState.new()
	economy.grant(BRONZE, 9)
	var invalid: Array = [
		null,
		[],
		{},
		{"balances": []},
		{"balances": {}},
		{"balances": {BRONZE: 1}},
		{"balances": {BRONZE: 1, SILVER: 1}},
		_with(-1),
		_with(0, -1),
		_with(0, 0, -1),
		_with(2.5),
		_with("7"),
		_with(true),
		_with(1.0e100),
		_with(0, 0, 1.0e100),
		{"balances": {BRONZE: 1, SILVER: 0, GOLD: 0}, "extra": 1},
		{"balances": {BRONZE: 1, SILVER: 0, GOLD: 0, "premium_gems": 3}},
		{"balances": {"whimsy_marks": 1, SILVER: 0, GOLD: 0}}
	]
	for data: Variant in invalid:
		if economy.load_data(data):
			failures.append("economy: load_data accepted %s." % str(data))
		if economy.get_balance(BRONZE) != 9:
			failures.append("economy: a rejected load_data must not change the live balance (%s)." % str(data))
	if not economy.load_data(_with(12.0, 3.0, 1.0)) or economy.to_data() != _with(12, 3, 1):
		failures.append("economy: whole-number floats from JSON must load as integers.")


func _test_to_data_round_trips_through_json(failures: Array[String]) -> void:
	var economy: EconomyState = EconomyState.new()
	economy.grant(BRONZE, 37)
	economy.grant(SILVER, 5)
	economy.grant(GOLD, 2)
	var reloaded: EconomyState = EconomyState.new()
	if not reloaded.load_data(JSON.parse_string(JSON.stringify(economy.to_data()))) or reloaded.to_data() != economy.to_data():
		failures.append("economy: every tier's balance must survive a JSON round trip.")


func _test_balance_cannot_overflow(failures: Array[String]) -> void:
	var economy: EconomyState = EconomyState.new()
	if not economy.load_data(_with(EconomyState.MAX_BALANCE, EconomyState.MAX_BALANCE, EconomyState.MAX_BALANCE)):
		failures.append("economy: the maximum balance must load for every tier.")
		return
	for currency: String in [BRONZE, SILVER, GOLD]:
		if economy.grant(currency, 1) or economy.get_balance(currency) != EconomyState.MAX_BALANCE:
			failures.append("economy: a grant beyond the maximum must be rejected for %s." % currency)


func _test_each_tier_is_an_independent_balance(failures: Array[String]) -> void:
	var economy: EconomyState = EconomyState.new()
	economy.grant(BRONZE, 4)
	economy.grant(SILVER, 3)
	economy.grant(GOLD, 1)
	if economy.to_data() != _with(4, 3, 1):
		failures.append("tiers: each grant must change only its own balance.")
	if not economy.spend(SILVER, 2) or economy.to_data() != _with(4, 1, 1):
		failures.append("tiers: spending one tier must not touch the others.")
	if economy.spend(GOLD, 2) or economy.to_data() != _with(4, 1, 1):
		failures.append("tiers: a failed spend must not touch any balance.")
	if economy.can_afford(SILVER, 2) or not economy.can_afford(BRONZE, 4):
		failures.append("tiers: affordability must be checked per tier, with no automatic conversion.")


func _test_tier_names_for_the_interface(failures: Array[String]) -> void:
	if (
		EconomyState.short_name(BRONZE) != "Bronze"
		or EconomyState.short_name(SILVER) != "Silver"
		or EconomyState.short_name(GOLD) != "Gold"
		or EconomyState.display_name(GOLD) != "Gold Marks"
		or EconomyState.display_name("mystery") != "mystery Marks"
	):
		failures.append("names: tiers must be called Bronze, Silver, and Gold Marks.")
	var expected: Dictionary = {
		0: "0", 7: "7", 9999: "9999", 10000: "10K", 12345: "12K", 999999: "999K",
		1000000: "1M", 3500000: "3M", EconomyState.MAX_BALANCE: "999M"
	}
	for amount: int in expected:
		if EconomyState.compact(amount) != expected[amount]:
			failures.append("names: compact(%d) must be '%s', got '%s'." % [amount, expected[amount], EconomyState.compact(amount)])
