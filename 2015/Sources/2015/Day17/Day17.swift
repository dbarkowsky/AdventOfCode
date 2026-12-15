//
//  Day17.swift
//  2015
//
//  Created by Dylan Barkowsky on 2026-12-15.
//

import Foundation

// I suspect this is meant to be a play on the Subset Sum problem.
// Thankfully, there's lots of info on this one
class Day17: Day {
    var buckets = Array<Int>()
    // Some globals for part 2
    var part2MinSize = Int.max
    var part2MinCount = 0
    
    override init(fileName: String) {
        super.init(fileName: fileName)
        let lines = input.split(whereSeparator: \.isNewline)
        for line in lines {
            buckets.append(Int(line)!)
        }
    }

    // This is a lot slower than I expected it to be, but it gets there.
    func Part01() -> Int {
        // little bit-shift trick to get count of combos
        let totalCombinations = 1 << buckets.count
        let targetSum = 150
        var matchCount = 0

        // So then we're using each combo number
        for mask in 0..<totalCombinations {
            var sum = 0
            var usedBuckets = 0
            // And for each item in our list of numbers
            for bitIndex in 0..<buckets.count {
                // This always confuses me, because the right edge of the mask is actually the index 0 in the array of numbers.
                // But comparing them with `&` will either give us a value (overlap) or 0 (no overlap)
                // And if there's overlap, then this particular index in the number array is contained in this mask,
                // which is just a representation of a combination of numbers.
                if (mask & (1 << bitIndex)) != 0 {
                    // It's in this, so add it to this temporary sum
                    sum += buckets[bitIndex]
                    usedBuckets += 1 // for part 2
                }
            }
            // and count if it matches our target
            if sum == targetSum {
                matchCount += 1
                
                // And some setup for part 2
                // If this combo is smaller than other previously found combos, then we reset the count and note the length.
                if usedBuckets < part2MinSize {
                    part2MinSize = usedBuckets
                    part2MinCount = 1
                } else if usedBuckets == part2MinSize {
                    part2MinCount += 1
                }
            }
        }
        return matchCount
    }

    func Part02() -> Int {
        return part2MinCount
    }
    
  
}
