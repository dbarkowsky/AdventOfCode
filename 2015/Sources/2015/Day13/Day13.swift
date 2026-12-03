//
//  Day13.swift
//  2015
//
//  Created by Dylan Barkowsky on 2026-12-03.
//

import Foundation

class Day13: Day {
    // Viewing this problem like a cyclical graph, non-directional.
    // We just need to find the route through all edges with the highest total edge value.
    // Is this just the travelling salesmen problem again?
    var realValues = [String: [String: Int]]()
    var simplifiedValues = [String: [String: Int]]()
    var names = Set<String>()
    override init(fileName: String) {
        super.init(fileName: fileName)
        let lines = input.split(whereSeparator: \.isNewline)
        for line in lines {
            // First, let's just get this data in a dictionary
            let tempLine = line
            let words = String(tempLine.dropLast()).split(separator: " ")
            let person1 = String(words.first!)
            let person2 = String(words.last!)
            names.insert(person1)
            names.insert(person2)
            // Need to know if it was lose or gain
            let isGain = line.contains("gain")
            // And how much. It's always the 4th element of the input line
            let value = Int(words[3])!
            // Then add to the realValues dict
            if realValues[person1] == nil {
                realValues[person1] = [String: Int]()
            }
            realValues[person1]![person2] = isGain ? value : value * -1
        }

        // Simplify the relations by only recording the diff between two people's happiness.
        let nameArray = Array(names)
        for nameIndex in 0..<names.count {
            var otherNameIndex = nameIndex + 1
            // for each combo of people
            while otherNameIndex < names.count {
                // get their names and values
                let person1 = nameArray[nameIndex]
                let person2 = nameArray[otherNameIndex]
                let person1Value = realValues[person1]![person2]!
                let person2Value = realValues[person2]![person1]!
                // find what the combined happiness is for their combo (aka a shared edge)
                let combinedHappiness = person1Value + person2Value
                // and insert it to our simplifiedValues dict
                if simplifiedValues[person1] == nil {
                    simplifiedValues[person1] = [String: Int]()
                }
                if simplifiedValues[person2] == nil {
                    simplifiedValues[person2] = [String: Int]()
                }
                simplifiedValues[person1]![person2] = combinedHappiness
                simplifiedValues[person2]![person1] = combinedHappiness
                otherNameIndex += 1
            }
        }
    }

    // Thinking I can just walk all paths in a BFS and see what the longest/heaviest path is
    func Part01() -> Int {
        // Using an array and not a set because I care about the order
        let seated = [String]()
        let first = names.first!
        return Seat(person: first, seated: seated, totalSoFar: 0)
    }

    // Add myself but with no weight on edges.
    func Part02() -> Int {
        let me = "Dylan"
        names.insert(me)
        simplifiedValues[me] = [:]

        for name in names where name != me {
            simplifiedValues[me]![name] = 0
            simplifiedValues[name]![me] = 0
        }

        // wow, a simpler way to do an array.
        return Seat(person: names.first!, seated: [], totalSoFar: 0)
    }

    func Seat(person: String, seated: [String], totalSoFar: Int) -> Int {
        // Make copy of seated
        var currentSeated = seated
        currentSeated.append(person)  // and seat them

        let lastSeated = currentSeated.last!
        let firstSeated = currentSeated.first!
        var totalToThisPoint = totalSoFar

        // If there's more than one person seated, we need to add the edge from last person seated to the person we're currently seating
        if currentSeated.count > 1 {
            let personBeforeLast = seated.last!
            let currentEdge = simplifiedValues[personBeforeLast]![lastSeated]!
            totalToThisPoint += currentEdge
        }

        // If everyone is seated, we need the last edge added. Just return that shared happiness from the last seated person to the starting person.
        if names.count == currentSeated.count {
            return totalToThisPoint + simplifiedValues[lastSeated]![
                firstSeated
            ]!
        }

        // For each unseated person that's not the starting person
        var maxBelow = Int.min
        for name in names {
            if !currentSeated.contains(name) {
                // Continue seating process. Only keep if better than existing max
                let value = Seat(
                    person: name,
                    seated: currentSeated,
                    totalSoFar: totalToThisPoint
                )
                if value > maxBelow {
                    maxBelow = value
                }
            }
        }
        return maxBelow
    }
}
