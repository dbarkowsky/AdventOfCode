//
//  Day22.swift
//  2015
//
//  Created by Dylan Barkowsky on 2026-12-30.
//

import Foundation

class Day22: Day {
    struct Spell {
        let cost: Int // in mana
        let name: String
        let damage: Int
        var turnsRemaining: Int
    }

    struct Player {
        var hp: Int
        var mana: Int
        var armour: Int
    }

    struct Enemy {
        var hp: Int = 0
        var damage: Int = 0
    }
    
    enum Next {
        case Player
        case Enemy
    }
    
    struct State {
        var player: Player
        var enemy: Enemy
        var manaUsed: Int
        var next: Next
        var effects: Array<Spell>
    }
    let startingPlayer = Player(
        hp: 50,
        mana: 500,
        armour: 0
    )
    var startingEnemy = Enemy()

    let spells = [
        "magicMissile",
        "drain",
        "shield",
        "poison",
        "recharge"
    ]
    let magicMissile = Spell(cost: 53, name: "magicMissile", damage: 4, turnsRemaining: 0)
    let drain = Spell(cost: 73, name: "drain", damage: 2, turnsRemaining: 0) // damage also heals user
    let shield = Spell(cost: 113, name: "shield", damage: 7, turnsRemaining: 6) // damage here is armour level
    let poison = Spell(cost: 173, name: "poison", damage: 3, turnsRemaining: 6)
    let recharge = Spell(cost: 229, name: "recharge", damage: 101, turnsRemaining: 5) // damage here is mana restore
//    let spells = [
//        Spell(cost: 53, name: "magicMissile", damage: 4, turnsRemaining: 0),
//        Spell(cost: 73, name: "drain", damage: 2, turnsRemaining: 0),
//        Spell(cost: 113, name: "shield", damage: 0, turnsRemaining: 6),
//        Spell(cost: 173, name: "poison", damage: 3, turnsRemaining: 0),
//        Spell(cost: 229, name: "recharge", damage: 0, turnsRemaining: 0)
//    ]

    override init(fileName: String) {
        super.init(fileName: fileName)
        let lines = input.split(whereSeparator: \.isNewline)
        for (index, line) in lines.enumerated() {
            let parts = line.split(separator: ": ")
            let value = Int(parts.last!)!
            switch index {
            case 0:
                startingEnemy.hp = value
                break
            case 1:
                startingEnemy.damage = value
                break
            default:
                break
            }
        }
    }

    var manaTracker = Int.max
    // Just need the cheapest route to a win, so we don't need to explore all routes.
    // Keep opting for the cheapest move, then continue that path, returning to the next most costly path if it fails.
    func Part01() -> Int {
        let startingState = State(player: startingPlayer, enemy: startingEnemy, manaUsed: 0, next: Next.Player, effects: [])
        let won = Turn(state: startingState)
        return manaTracker
    }

    // Same thing, but hard mode option
    func Part02() -> Int {
        manaTracker = Int.max // forgetting this got me!
        let startingState = State(player: startingPlayer, enemy: startingEnemy, manaUsed: 0, next: Next.Player, effects: [])
        let won = Turn(state: startingState, isHard: true)
        return manaTracker
    }
    
    // Executes a single turn.
    // Returns bool indicating if the player won or not. True == enemy is dead, False == player is dead or has no means of gaining mana.
    func Turn(state: State, isHard: Bool = false) -> Bool {
//        print(state.player, state.enemy, state.effects)
        var nextEffects = Array<Spell>()
        var player = state.player
        var enemy = state.enemy
        var manaUsed = state.manaUsed
        
        // if this path isn't better than our current best, then there's no point continuing
        if manaUsed >= manaTracker {
            return false
        }
        
        // Effects apply regardless of whose turn it is
        if state.next == .Enemy {
            player.armour = 0 // assume shield expired. It will reapply this turn if not.
        }
        
        // If hard mode, take one tick of damage on player's turn
        if isHard && state.next == .Player {
            player.hp -= 1
        }
        
        if player.hp <= 0 {
            return false
        }
        
        for spell in state.effects {
            // Do effect
            switch spell.name {
            case "shield":
                player.armour = shield.damage
                break
            case "poison":
                enemy.hp -= poison.damage
                break
            case "recharge":
                player.mana += recharge.damage
                break
            default:
                break
            }
            // If duration is >1, keep it on the effects queue
            if spell.turnsRemaining > 1 {
                var reducedSpell = spell
                reducedSpell.turnsRemaining -= 1
                nextEffects.append(reducedSpell)
            }
        }
        
        // This didn't affect the answer, and it actually slows it down, only a few milliseconds but consistently.
        // too mana poor to cast anything.
//        if player.mana < magicMissile.cost {
//            return false
//        }
        
        // Is enemy dead from effects?
        if enemy.hp <= 0 {
            manaTracker = min(manaUsed, manaTracker)
            return true
        }

        if state.next == Next.Player {
            var won = false
            
            // Branch time, casting spells, starting with lowest-cost mana spell.
            // They are already arranged this way
            for spell in spells {
                var tempPlayer = player
                var tempEnemy = enemy
                var tempNextEffect = nextEffects
                var tempManaUsed = manaUsed
                
                switch spell {
                case "magicMissile":
                    if tempPlayer.mana < magicMissile.cost{
                        // Can't cast, continue
                        continue
                    }
                    tempPlayer.mana -= magicMissile.cost
                    tempManaUsed += magicMissile.cost
                    tempEnemy.hp -= magicMissile.damage
                    break
                case "drain":
                    if tempPlayer.mana < drain.cost{
                        continue
                    }
                    tempPlayer.mana -= drain.cost
                    tempManaUsed += drain.cost
                    tempPlayer.hp += drain.damage
                    tempEnemy.hp -= drain.damage
                    break
                case "shield":
                    if tempPlayer.mana < shield.cost{
                        continue
                    }
                    // not valid if already in effect
                    if tempNextEffect.contains(where: { $0.name == "shield"}){
                        continue
                    }
                    tempPlayer.mana -= shield.cost
                    tempManaUsed += shield.cost
                    tempNextEffect.append(shield)
                    break
                case "poison":
                    if tempPlayer.mana < poison.cost{
                        continue
                    }
                    if tempNextEffect.contains(where: { $0.name == "poison"}){
                        continue
                    }
                    tempPlayer.mana -= poison.cost
                    tempManaUsed += poison.cost
                    tempNextEffect.append(poison)
                    break
                case "recharge":
                    if tempPlayer.mana < recharge.cost{
                        // Can't cast, continue
                        continue
                    }
                    if tempNextEffect.contains(where: { $0.name == "recharge"}){
                        continue
                    }
                    tempPlayer.mana -= recharge.cost
                    tempManaUsed += recharge.cost
                    tempNextEffect.append(recharge)
                    break
                default:
                    break
                }
                
                // Is enemy dead?
                if tempEnemy.hp <= 0 {
                    manaTracker = min(tempManaUsed, manaTracker)
                    won = true
                    continue
                }
                
                // Then recurse to find if this worked or not
                let newState = State(
                    player: tempPlayer, enemy: tempEnemy, manaUsed: tempManaUsed, next: Next.Enemy, effects: tempNextEffect
                )
                if Turn(state: newState, isHard: isHard) {
                    won = true
                }
            }
            return won
            
        } else {
            
            // Enemy attacks
            player.hp -= max(1, enemy.damage - player.armour)
            // Check if player is dead
            if player.hp <= 0 {
                return false
            }
            
            // Move on to player turn
            let newState = State(
                player: player, enemy: enemy, manaUsed: manaUsed, next: Next.Player, effects: nextEffects
            )
            return Turn(state: newState, isHard: isHard)
        }
    }
}
