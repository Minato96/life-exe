extends SceneTree

## AdService contract test. The MVP must not reward without a completed
## provider callback and must reject redeeming the same transaction twice.

var passed := 0
var failed := 0


func _init() -> void:
	var ads := AdService.new()
	_check(not ads.is_available(), "ads unavailable by default")
	var result := ads.present_rewarded("offline_bonus")
	_check(not result["ok"], "presentation fails when unavailable")
	_check(result["transaction_id"] == "", "no transaction id without provider")
	ads.configure_mock(true)
	var completed := ads.present_rewarded("offline_bonus")
	_check(completed["ok"] and completed["rewarded"], "mock presentation completes")
	_check(ads.redeem_reward(str(completed["transaction_id"])), "first redemption succeeds")
	_check(not ads.redeem_reward(str(completed["transaction_id"])), "duplicate redemption rejected")
	_check(not ads.redeem_reward(""), "empty transaction rejected")
	ads.configure_mock(false)
	_check(not ads.is_available(), "provider can be disabled again")
	if failed == 0:
		print("RESULT: PASS — %d ad checks" % passed)
		quit(0)
	else:
		print("RESULT: FAIL — %d failed" % failed)
		quit(1)


func _check(condition: bool, message: String) -> void:
	if condition:
		passed += 1
		print("  ok  " + message)
	else:
		failed += 1
		print("  FAIL " + message)
