extends RefCounted
class_name HubEffects

const BASE_TRAY_CAPACITY: int = 4
const MAX_TRAY_CAPACITY: int = 8

static func tray_capacity(installed_upgrade_ids: Array, nursery_catalog: NurseryCatalog) -> int:
	var capacity: int = BASE_TRAY_CAPACITY
	for upgrade_id: String in installed_upgrade_ids:
		var definition: Dictionary = nursery_catalog.get_definition(upgrade_id)
		for effect: Dictionary in definition.get("effects", []):
			if str(effect.get("type", "")) == "tray_capacity":
				capacity += clampi(int(effect.get("slots", 0)), 0, 4)
	return mini(capacity, MAX_TRAY_CAPACITY)

static func generator_extra_output(generator_id: String, installed_upgrade_ids: Array, nursery_catalog: NurseryCatalog) -> int:
	var extra: int = 0
	for upgrade_id: String in installed_upgrade_ids:
		var definition: Dictionary = nursery_catalog.get_definition(upgrade_id)
		for effect: Dictionary in definition.get("effects", []):
			if str(effect.get("type", "")) == "generator_extra_output" and str(effect.get("generator_id", "")) == generator_id:
				extra = maxi(extra, clampi(int(effect.get("extra", 0)), 0, 2))
	return extra

static func released_order_chains(installed_upgrade_ids: Array, nursery_catalog: NurseryCatalog) -> Array[String]:
	var result: Array[String] = []
	for upgrade_id: String in installed_upgrade_ids:
		var definition: Dictionary = nursery_catalog.get_definition(upgrade_id)
		for effect: Dictionary in definition.get("effects", []):
			if str(effect.get("type", "")) == "unlock_orders":
				var chain_id: String = str(effect.get("chain_id", ""))
				if not chain_id.is_empty() and not result.has(chain_id): result.append(chain_id)
	return result
