class_name AdService
extends RefCounted

## Monetization boundary. The MVP ships with ads unavailable by design; this
## interface exists so a future rewarded-ad provider can be added without
## touching simulation/economy code. No real ad units or SDK are included.
##
## Rules encoded here:
## - gameplay never blocks on availability;
## - a reward is only granted after a provider callback marks completion;
## - a transaction id can be redeemed exactly once;
## - no reward is granted for skipped/failed presentations.

signal availability_changed(available: bool)
signal presentation_finished(placement: String, success: bool)

enum Provider { NONE, MOCK }

var provider: int = Provider.NONE
var _completed_transactions: Dictionary = {}
var _presenting := false


func is_available() -> bool:
	return provider == Provider.MOCK and not _presenting


func provider_name() -> String:
	match provider:
		Provider.MOCK:
			return "mock"
		_:
			return "none"


func configure_mock(enabled: bool) -> void:
	provider = Provider.MOCK if enabled else Provider.NONE
	availability_changed.emit(is_available())


func present_rewarded(placement: String) -> Dictionary:
	## The MVP has no provider. Returning a structured failure keeps callers
	## total and prevents accidental "free" rewards.
	if not is_available():
		return {"ok": false, "rewarded": false, "reason": "Rewarded ads are unavailable.", "transaction_id": ""}
	_presenting = true
	var tx := "mock_%s_%d" % [placement, Time.get_ticks_usec()]
	_presenting = false
	var result := {"ok": true, "rewarded": true, "reason": "", "transaction_id": tx}
	presentation_finished.emit(placement, true)
	return result


func redeem_reward(transaction_id: String) -> bool:
	## Exactly-once guard for any provider callback.
	if transaction_id.is_empty() or _completed_transactions.has(transaction_id):
		return false
	_completed_transactions[transaction_id] = true
	return true


func clear_test_state() -> void:
	_completed_transactions.clear()
	_presenting = false
