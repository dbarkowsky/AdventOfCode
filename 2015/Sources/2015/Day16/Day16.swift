//
//  Day16.swift
//  2015
//
//  Created by Dylan Barkowsky on 2026-12-15.
//

import Foundation

class Day16: Day {
    // Some predetermined data for this one from the puzzle text, not input
    let auntFacts = [
        "children": 3,
        "cats": 7,
        "samoyeds": 2,
        "pomeranians": 3,
        "akitas": 0,
        "vizslas": 0,
        "goldfish": 5,
        "trees": 3,
        "cars": 2,
        "perfumes": 1,
    ]
    
    // Just save the number of the aunts who match
    var matchingAunts = Set<Int>()
    var aunts = Array<[String: Int]>()
    
    override init(fileName: String) {
        super.init(fileName: fileName)
        let lines = input.split(whereSeparator: \.isNewline)
        for line in lines {
            let parts = line.replacingOccurrences(of: ",", with: "")
                .replacingOccurrences(of: ":", with: "")
                .split(
                separator: " "
            )
            
            var aunt = [String:Int]()
            for index in stride(from: 2, to: parts.count, by: 2) {
                aunt[String(parts[index])] = Int(parts[index + 1])
            }
            aunts.append(aunt)
        }
    }


    // Find aunt that matches auntFacts
    func Part01() -> Int {
        for (index, aunt) in aunts.enumerated() {
            if IsPossibleMatch(aunt: aunt){
                // +1 because aunt numbers are 1-500, not 0-499
                // There's an assumption for this puzzle that only a single aunt matches. Turns out to be true.
                return index + 1
            }
        }
        return -1
    }

    // Pretty much the same, but some extra constraints around matches
    func Part02() -> Int {
        for (index, aunt) in aunts.enumerated() {
            if IsPossibleMatchPart2(aunt: aunt){
                // +1 because aunt numbers are 1-500, not 0-499
                return index + 1
            }
        }
        return -1
    }
    
    // Just checking all the known keys of an aunt against our aunt facts
    func IsPossibleMatch(aunt: [String:Int]) -> Bool {
        for key in aunt.keys {
            if aunt[key] != auntFacts[key] {
                return false
            }
        }
        return true
    }
    
    // Same, but some extra comparison options
    func IsPossibleMatchPart2(aunt: [String:Int]) -> Bool {
        for key in aunt.keys {
            if key == "cats" || key == "trees"{
                // key now means there are more than that many
                // so if we know our aunt has the same or fewer, it can't be this one
                if aunt[key]! <= auntFacts[key]! {
                    return false
                }
            } else if key == "pomeranians" || key == "goldfish" {
                // key now means there are less than that many
                // So if aunt has more or greater, it's not her
                if aunt[key]! >= auntFacts[key]! {
                    return false
                }
            } else{
                if aunt[key] != auntFacts[key] {
                    return false
                }
            }
        }
        return true
    }
}
