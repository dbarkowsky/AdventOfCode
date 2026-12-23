//
//  Day20.swift
//  2015
//
//  Created by Dylan Barkowsky on 2026-12-22.
//

import Foundation

// Today I learned: you can use `swift run -c release` and it is way faster than debugging mode
// For reference, this takes 0.81s in release and 6.33 in debugging. 
class Day20: Day {
    var factorCache: [Int: Set<Int>] = [1: []]
    var target = 0

    override init(fileName: String) {
        super.init(fileName: fileName)
        let lines = input.split(whereSeparator: \.isNewline)
        if let first = lines.first {
            target = Int(first)!
        }
    }

    // Thought I should be able to do this as a formula with the house number as the only variable, but...
    // The presents delivered isn't a linearly-increasing amount, so something like a binary search wouldn't find it.
    // We might actually have to count up..
    // Also wanted to skip large sections at a time, but does that save time if we need the factors anyway?
    // Tried it += 10. Saved only 0.03s and that only works because I knew the answer was divisible by 10
    func Part01() -> Int {
        var house = 1
        while true {
            let factors = GetFactorsOfNumber(house)
            let presents = factors.reduce(0, +) * 10
            if presents >= target {
                return house
            }
            house += 1
        }
    }

    func Part02() -> Int {
        var house = 1
        while true {
            let factors = GetFactorsOfNumber(house)

            // An elf only delivers to this house if they haven't already visited 50 houses.
            // Since an elf visits houses elf, 2*elf, ..., 50*elf, their max house is elf * 50.
            let validElves = factors.filter { elf in
                elf * 50 >= house
            }

            let presents = validElves.reduce(0, +) * 11
            if presents >= target {
                return house
            }
            house += 1
        }
    }

    // Needed to determine which elves stop at which house number.
    // e.g. If we think of house 8, then elves 1, 2, 4, and 8 should stop there (all the factors).
    // Learned that we can use this _ to avoid having to specify the arguement every time
    func GetFactorsOfNumber(_ num: Int) -> Set<Int> {
        // Skip anything we've already calculated
        if let cached = factorCache[num] {
            return cached
        }

        // start with 1 and itself
        var factors: Set<Int> = [1, num]
        // only need to go as far as the square root of the number
        let limit = Int(Double(num).squareRoot())

        // cause we don't do anything for house 1
        if limit >= 2 {
            // check all the divisors up to that
            for divisor in 2...limit {
                // It's actually running faster without this... but only by 0.02 seconds or so
                // I just thought there were some that definitely wouldn't be needed, but these checks actually add time
                //                if CanSkip(num: num, divisor: divisor) {
                //                    continue
                //                }

                // if it doesn't divide evently, it's not a factor
                if num % divisor == 0 {
                    let partner = num / divisor
                    // This should be fast, as things below this number should already be cached
                    let partnerFactors = GetFactorsOfNumber(partner)
                    factors.formUnion(partnerFactors)

                    // This part hurt my brain but...
                    // by multiplying all factors, we get ones not directly found by the partner
                    // e.g. 12 / 2 gives partner of 6
                    // So partner factors are [1, 2, 3, 6], but multiplying them by 2 and removing duplicates (via the set)
                    // gives [1, 2, 3, 4 (2*2), 6], so we got that extra factor of 12 just by doing this.
                    // It apparently works for any number. Math is hard.
                    for f in partnerFactors {
                        factors.insert(f * divisor)
                    }
                    break  // First clean divisor gives us all remaining factors via the cache
                }
            }
        }

        factorCache[num] = factors
        return factors
    }

    // Thought this would speed things up. It didn't
    // Idea was to skip divisors if the number didn't split obviously by them
    func CanSkip(num: Int, divisor: Int) -> Bool {
        // Skip even divisors when num is odd
        if divisor % 2 == 0 && num % 2 == 1 {
            return true
        }

        // Only compute the digit sum when checking divisor == 3
        if divisor == 3 && SumDigits(of: num) % 3 != 0 {
            return true
        }

        // Use `% 10` to get the last base-10 digit
        let lastDigit = num % 10

        // Skip 5 if the last digit is neither 0 nor 5
        if divisor == 5 && lastDigit != 0 && lastDigit != 5 {
            return true
        }

        // Skip 10 if the last digit is not 0
        if divisor == 10 && lastDigit != 0 {
            return true
        }

        return false
    }

    func SumDigits(of number: Int) -> Int {
        var n = abs(number)
        var sum = 0
        while n > 0 {
            sum += n % 10
            n /= 10
        }
        return sum
    }

    // This is a nice solution that others were doing.
    // It's actually faster, and likely has less footprint, but I was dedicated to my original idea.
    // It's also way easier to adapt for part 2...
    func Part01Alternate(target: Int) -> Int {
        let limit = target / 10
        var houses = Array(repeating: 0, count: limit + 1)

        // Each elf delivers presents to every multiple of their own number
        for elf in 1...limit {
            let presents = elf * 10
            // stride does a lot of the heavy lifting as the elf moves from house to house
            for house in stride(from: elf, through: limit, by: elf) {
                houses[house] += presents
            }
        }

        // Find the lowest house number that reached the target
        return houses.firstIndex { $0 >= target } ?? -1
    }
}
