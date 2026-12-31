//
//  Day25.swift
//  2015
//
//  Created by Dylan Barkowsky on 2026-12-31.
//

import Foundation

class Day25: Day {
    var targetX = -1
    var targetY = -1
    let startingNumber = 20_151_125
    let startingPoint = (x: 1, y: 1)
    override init(fileName: String) {
        super.init(fileName: fileName)
        let line = input.split(whereSeparator: \.isNewline).first!
        let numbers = line.matches(of: #/\d+/#).compactMap { Int($0.output) }
        targetX = numbers.first!
        targetY = numbers.last!
    }

    // I was worried that brute forcing this would take forever, but it's actually very quick.
    // 0.068 seconds...
    func Part01() -> Int {
        var complete = false
        var currentNumber = startingNumber
        var currentPoint = startingPoint
        while !complete {
            currentNumber = NextValue(prev: currentNumber)
            currentPoint = NextPoint(prev: currentPoint)
            if currentPoint.x == targetX && currentPoint.y == targetY {
                complete = true
            }
        }
        return currentNumber
    }

    // No part 2 on day 25. You get the star by having all other stars.
    func Part02() -> Int {
        return -1
    }

    func NextValue(prev: Int) -> Int {
        return (prev * 252533) % 33_554_393
    }

    // x == row, y == column
    func NextPoint(prev: (x: Int, y: Int)) -> (x: Int, y: Int) {
        if prev.x == 1 {
            return (x: prev.y + 1, y: 1)
        }
        return (x: prev.x - 1, y: prev.y + 1)
    }
}
