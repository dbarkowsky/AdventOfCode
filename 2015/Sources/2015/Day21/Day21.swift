//
//  Day21.swift
//  2015
//
//  Created by Dylan Barkowsky on 2026-12-23.
//

import Foundation

class Day21: Day {
    struct Item {
        var cost: Int
        var damage: Int
        var armour: Int
    }

    // Costs are unique per stream, so these can double as keys
    // and because everything only increases a stat by 1, they all contribute equally and can be treated similarly
    var weapons = [Item]([
        Item(cost: 8, damage: 4, armour: 0),
        Item(cost: 10, damage: 5, armour: 0),
        Item(cost: 25, damage: 6, armour: 0),
        Item(cost: 40, damage: 7, armour: 0),
        Item(cost: 74, damage: 8, armour: 0),
    ])
    var armour = [Item]([
        Item(cost: 13, damage: 0, armour: 1),
        Item(cost: 31, damage: 0, armour: 2),
        Item(cost: 53, damage: 0, armour: 3),
        Item(cost: 75, damage: 0, armour: 4),
        Item(cost: 102, damage: 0, armour: 5),
    ])
    var rings = [Item]([
        Item(cost: 25, damage: 1, armour: 0),
        Item(cost: 50, damage: 2, armour: 0),
        Item(cost: 100, damage: 3, armour: 0),
        Item(cost: 20, damage: 0, armour: 1),
        Item(cost: 40, damage: 0, armour: 2),
        Item(cost: 80, damage: 0, armour: 3),
    ])

    struct Player {
        var hp: Int
        var weapon: Item
        var armour: Item?
        var ring1: Item?
        var ring2: Item?
    }

    struct Enemy {
        var hp: Int = 0
        var damage: Int = 0
        var armour: Int = 0
    }

    // Start player with best everything
    // There's an assumption here that the best loadout includes one of each type of ring, not a +3 and +2 from the same path.
    var player = Player(
        hp: 100,
        weapon: Item(cost: 74, damage: 8, armour: 0),
        armour: Item(cost: 102, damage: 0, armour: 5),
        ring1: Item(cost: 100, damage: 3, armour: 0),
        ring2: Item(cost: 80, damage: 0, armour: 3)
    )
    var enemy = Enemy()

    override init(fileName: String) {
        super.init(fileName: fileName)
        let lines = input.split(whereSeparator: \.isNewline)
        for (index, line) in lines.enumerated() {
            let parts = line.split(separator: ": ")
            let value = Int(parts.last!)!
            switch index {
            case 0:
                enemy.hp = value
                break
            case 1:
                enemy.damage = value
                break
            case 2:
                enemy.armour = value
                break
            default:
                break
            }
        }
    }

    // Player tries to fight enemy.
    // If they lose, degrade the most expensive item to the next most expensive item in its category.
    // Dagger is the cheapest overall, so we benefit in a way that it will never be chosen (it also is not allowed to be unequipped)
    // If it's the cheapest of its category, then unequip it
    // Then try to fight again and repeat
    func Part01() -> Int {
        var won = DoesPlayerWin(player)

        while won {
            DowngradePlayer()
            won = DoesPlayerWin(player)
        }
        return CalculatePlayerWorth(player)
    }

    // most amount spent to lose
    // but this is just one below least spent to win, right? -> turns out no.
    // the way we downgrade the player is too optimal, but we need weird builds that are expensive but useless
    // must check each combo of items and track costs
    // this is sad because I could have just done this once for part 1 and 2 at the same time...
    func Part02() -> Int {
        // make combos
        // We'll use the index of every section, but add nil by to the options
        let armourOptions: [Item?] = [nil] + armour
        let ringOptions: [Item?] = [nil] + rings
        var playerCombos = [Player]()
        // note that weapons has no +1 because it can't be nil
        for weapon in weapons {
            for armourItem in armourOptions {
                // Case 1: 0 rings
                playerCombos.append(Player(hp: 100, weapon: weapon, armour: armourItem, ring1: nil, ring2: nil))
                
                // Case 2: 1 or 2 rings (using indices 0...6 where 0 is nil)
                for r1 in 0..<ringOptions.count {
                    for r2 in (r1 + 1)..<ringOptions.count {
                        playerCombos.append(Player(
                            hp: 100,
                            weapon: weapon,
                            armour: armourItem,
                            ring1: ringOptions[r1],
                            ring2: ringOptions[r2]
                        ))
                    }
                }
            }
        }
        // Now check all the players, tracking max loss (and min win, although we already did part 1)
        var minWin = Int.max
        var maxLoss = Int.min
        for localPlayer in playerCombos{
            let isWin = DoesPlayerWin(localPlayer)
            let worth = CalculatePlayerWorth(localPlayer)
            if isWin && worth < minWin{
                minWin = worth
            } else if !isWin && worth > maxLoss {
                maxLoss = worth
            }
        }
        return maxLoss
    }

    func DowngradePlayer() {
        // Identify most expensive item
        let maxValue = max(
            player.weapon.cost,
            player.armour?.cost ?? 0,
            player.ring1?.cost ?? 0,
            player.ring2?.cost ?? 0
        )
        // Determine category to downgrade
        switch maxValue {
        case player.weapon.cost:
            // Filter out more expensive or equal options
            let availableWeapons = weapons.filter({ $0.cost < player.weapon.cost })
            let nextBest = availableWeapons.max(by: { $0.cost < $1.cost })
            player.weapon = nextBest! // guaranteed only by the fact the dagger is the cheapest item
            break
        case player.armour?.cost:
            // Filter out more expensive or equal options
            let availableArmour = armour.filter({ $0.cost < player.armour!.cost }) // armour must be on, or this wouldn't have matched
            let nextBest = availableArmour.max(by: { $0.cost < $1.cost })
            player.armour = nextBest // could set to nil, but that's ok. That's unequipped functionally.
            break
        case player.ring1?.cost:
            // if this ring is most expensive, than the other is automatically lower
            // we need all rings lower than that ring.
            // but if it's nil, then there will be none and we can unequip this right now
            if player.ring2 == nil {
                player.ring1 = nil
                break
            }
            let availableRings = rings.filter({ $0.cost < player.ring2!.cost })
            let nextBest = availableRings.max(by: { $0.cost < $1.cost })
            player.ring1 = nextBest
            break
        case player.ring2?.cost:
            // same but reversed for ring 1
            if player.ring1 == nil {
                player.ring2 = nil
                break
            }
            let availableRings = rings.filter({ $0.cost < player.ring1!.cost })
            let nextBest = availableRings.max(by: { $0.cost < $1.cost })
            player.ring2 = nextBest
            break
        default:
            // Should never reach this
            break
        }
    }

    func DoesPlayerWin(_ player: Player) -> Bool {
        // Work with copies so we don't mess up originals
        var playerCopy = player
        var enemyCopy = enemy

        // min damage of 1
        while true {
            // Player attacks enemy
            enemyCopy.hp -= max(CalculatePlayerAttack(player) - enemyCopy.armour, 1)
            if enemyCopy.hp <= 0 {
                return true
            }
            // Enemy attacks player
            playerCopy.hp -= max(enemyCopy.damage - CalculatePlayerDefense(player), 1)
            if playerCopy.hp <= 0 {
                return false
            }
        }
    }

    func CalculatePlayerAttack(_ player: Player) -> Int {
        var attack = 0
        attack += player.weapon.damage
        if player.ring1 != nil {
            attack += player.ring1!.damage
        }
        if player.ring2 != nil {
            attack += player.ring2!.damage
        }
        return attack
    }

    func CalculatePlayerDefense(_ player: Player) -> Int {
        var defense = 0
        if player.armour != nil {
            defense += player.armour!.armour
        }
        if player.ring1 != nil {
            defense += player.ring1!.armour
        }
        if player.ring2 != nil {
            defense += player.ring2!.armour
        }
        return defense
    }

    func CalculatePlayerWorth(_ player: Player) -> Int {
        var worth = 0
        worth += player.weapon.cost
        if player.armour != nil {
            worth += player.armour!.cost
        }
        if player.ring1 != nil {
            worth += player.ring1!.cost
        }
        if player.ring2 != nil {
            worth += player.ring2!.cost
        }
        return worth
    }
}
