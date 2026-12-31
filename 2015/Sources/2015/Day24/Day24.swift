//
//  Day24.swift
//  2015
//
//  Created by Dylan Barkowsky on 2026-12-31.
//

import Foundation

class Day24: Day {
    var packages = [Int]()
    override init(fileName: String) {
        super.init(fileName: fileName)
        let lines = input.split(whereSeparator: \.isNewline)
        for (_, line) in lines.enumerated() {
            packages.append(Int(line)!)
        }
        packages.reverse() // Because we want to deal with the highest number first
    }

    // three groups need same weight
    // first group needs fewest packages
    // first group also needs smallest "quantum entanglement" (product of weights)
    // suspicion: first group must have the highest number
    func Part01() -> Int {
        return Run(totalBuckets: 3)
    }

    // Seems like the same thing, but we have 4 groups instead of 3
    func Part02() -> Int {
        return Run(totalBuckets: 4)
    }
    
    // Separated this out to reuse for part 2
    func Run(totalBuckets: Int) -> Int {
        // Start trying combos of numbers
        // If the sum of the remainder of the weights is even, it's a candidate,
        // but only if half that amount needs to equal the first group.

        var validCombos = [[Int]]()
        var smallestSizeFound = false

        // tuple that holds the combo and the last index of where we last added something from the packages list
        var currentLevel: [(combo: [Int], lastIndex: Int)] = [([], -1)]
        // We can stop after the smallest ones are found, as that's more important than the QE value
        while !smallestSizeFound {
            var nextLevel: [(combo: [Int], lastIndex: Int)] = []
            // Look at combos we've already tried...
            for item in currentLevel {
                let nextIndex = item.lastIndex + 1  // so we avoid duplicates
                guard nextIndex < packages.count else { continue } // this doesn't come into play, but avoids a potential range issue below

                // ...and add another number
                for i in nextIndex..<packages.count {
                    let newCombo = item.combo + [packages[i]] // wow, arrays can just append like this. Makes sense when immutable.
                    // Does this combo satisfy our baseline checks for value quality?
                    let remainder = GetRemainingPackages(packages, newCombo)
                    let isValid = Sum(newCombo) == Sum(remainder)/(totalBuckets - 1)
                    if isValid {
                        smallestSizeFound = true
                        validCombos.append(newCombo)
                    }
                    nextLevel.append((combo: newCombo, lastIndex: i))
                }
            }
            
            // Move to the next size up
            currentLevel = nextLevel
        }
        // At this point, we have a list of the groups that seemingly satisfy the smallest first group rule
        // How do we know which ones the remainder splits evenly into the two remaining groups? Is it automatic?
        
        // Turns out it didn't matter. The lowest QE here also happens to work, although I'm not sure if always true.
        var lowestQE = Int.max
        for combo in validCombos {
            lowestQE = min(lowestQE, CalculateQuantumEntanglement(combo))
        }
        
        return lowestQE
    }

    func CalculateQuantumEntanglement(_ bucket: [Int]) -> Int {
        return bucket.reduce(1, { $0 * $1 })
    }

    func Sum(_ bucket: [Int]) -> Int {
        return bucket.reduce(0, { $0 + $1 })
    }

    func GetRemainingPackages(_ baseGroup: [Int], _ toRemove: [Int])
        -> [Int]
    {
        var copy = baseGroup
        for value in toRemove {
            if let index = copy.firstIndex(of: value) {
                copy.remove(at: index)
            }
        }
        
        return copy
    }
}
