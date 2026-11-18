//
//  Day10.swift
//  2015
//
//  Created by Dylan Barkowsky on 2026-11-18.
//

import Foundation

class Day10: Day {
    var digits = ""
    // One cache for each direction to avoid redoing operations
    // Ended up unused...
    var expandCache = [String: String]()
    var contractCache = [String: String]()

    override init(fileName: String) {
        super.init(fileName: fileName)
        if let puzzleInput = input.split(whereSeparator: \.isNewline).first {
            digits = String(puzzleInput)
        }
    }

    // 40 times iterating contractions
    func Part01() -> Int {
        var result = digits
        for _ in 1...40 {
            //            print("Loop \(loop): \(result.count) characters")
            result = Contract(input: result)
        }
        return result.count
    }

    // Same thing but 50 times
    func Part02() -> Int {
        var result = digits
        for _ in 1...50 {
            //            print("Loop \(loop): \(result.count) characters")
            result = Contract(input: result)
        }
        return result.count
    }

    // This solution gleaned from the solutions thread.
    // So much simpler than I was thinking, but I tried to do too much...
    func Contract(input: String) -> String {
        var result = ""
        var count = 0
        var previous: Character? = nil

        for char in input {
            // If it's the same, just keep counting.
            if char == previous {
                count += 1
            } else {
                // This was tricky for me to follow.
                // Just checking that previous is not nil (first loop)
                // if not, then record the count and value
                if let previous = previous {
                    result += "\(count)\(previous)"
                }

                // Otherwise we're resetting the count.
                previous = char
                count = 1
            }
        }

        if let previous = previous {
            result += "\(count)\(previous)"
        }

        return result
    }

    // First attempt. This always overloaded in some way at the 30th iteration.
    // Not sure what's happening, but it's slow, and it eventually goes out of bounds somehow.
    func OriginalContract(input: String) -> String {
        // Is this already in the cache? Use that value.
        if let cachedValue = contractCache[input] {
            return cachedValue
        }
        var returnValue = ""
        // If it's one character long, we don't need anything fancy.
        if input.count == 1 {
            returnValue = "1\(input)"
        } else if Set(input).count == 1 {
            // Then these are all the same number
            returnValue = "\(input.count)\(input.first!)"
        } else {
            // Otherwise, identify breaks in repeating numbers, maybe just the end piece.
            // Check if substrings are in cache by recursively calling the Contract function.
            let (body, tail) = SeparateRepeatingTail(input: input)
            // Return value is the combination of recursive results.
            returnValue = OriginalContract(input: body)
            if tail != nil {
                returnValue += OriginalContract(input: tail!)
            }
        }

        // Add results to cache first!
        contractCache[input] = returnValue
        return returnValue
    }

    // Both Expand and Contract functions feel like they would benefit from the trimming algorithm going from both ends
    // in case there's a cache match found quicker from one side over the other.
    // I'm just not sure how best to implement that. Might not see significant gains.

    // Turns out I didn't even need this one, but I was trying to predict part 2...
    func Expand(input: String) -> String {
        // Is this already in the cache? Use that value.
        if let cachedValue = expandCache[input] {
            return cachedValue
        }
        // Can use same recursive approach as the Contract func if not.
        // There's an advantage here where we know it's always pairs of two, so just trim two at a time.
        var returnValue = ""
        if input.count > 2 {
            // tail is what we cut off, body is the remainder.
            let tail = String(input.suffix(2))
            let body = String(input.dropLast(2))
            returnValue = Expand(input: body) + Expand(input: tail)
        } else {
            // Must do the expansion if there are only two numbers in the string.
            let count = Int(String(input.first!))!
            let number = String(Array(input).last!)

            for _ in 1...count {
                returnValue += number
            }
        }
        // Add results to cache first.
        expandCache[input] = returnValue
        return returnValue
    }

    func SeparateRepeatingTail(input: String) -> (body: String, tail: String?) {
        var currentIndex = input.count - 1
        let comparativeValue = String(input.last!)

        while currentIndex > 0 {
            currentIndex -= 1
            let charIndex = input.index(
                input.startIndex,
                offsetBy: currentIndex
            )
            let char = String(input[charIndex])
            // If they aren't the same, then we found the break.
            if char != comparativeValue {
                // same tail and body break as before.
                let body = String(input.prefix(currentIndex + 1))
                let tail = String(
                    input.suffix(input.count - (currentIndex + 1))
                )
                return (body, tail)
            }
        }
        // At this point, we can assume the whole input was the same number
        return (input, nil)
    }
}
