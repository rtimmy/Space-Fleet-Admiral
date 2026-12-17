class_name BuildingList
extends VBoxContainer
## The ships under construction, soonest first. Shown below the fleet, where each ship appears when finished.

var _cards: Array[BuildingCard] = []


func show_building(sim: Simulation) -> void:
	var orders := sim.economy.building()
	var captains := sim.roster.captains_for_new_ships(sim)
	while _cards.size() < orders.size():
		_cards.append(BuildingCard.new())
		add_child(_cards.back())
	for i in _cards.size():
		_cards[i].visible = i < orders.size()
		if _cards[i].visible:
			_cards[i].show_order(sim, orders[i], captains.get(orders[i]))
