//
//  Day18.swift
//  2015
//
//  Created by Dylan Barkowsky on 2026-12-18.
//

import Foundation

// Another one that I thought would be great for sets.
// But this solution turned out to be very slow, I think because I iterate through the whole grid each time.
// I later tested this against a solution that uses a single array to track each set of lights, and it was only 25% faster (less than a second).
class Day18: Day {
    // This is how I learn there are structs in Swift...
    struct Light: Hashable {
      let x: Int
      let y: Int
    }
    // If it's on, it's here. Otherwise, it's off.
    var on = Set<Light>()
    // One for a previous iteration (or first) and one for tracking the new iteration
    var oldOn = Set<Light>()
    var newOn = Set<Light>()
    
    var bankY = 0 // Width
    var bankX = 0 // Height
    
    override init(fileName: String) {
        super.init(fileName: fileName)
        let lines = input.split(whereSeparator: \.isNewline)
        bankX = lines.count
        for (x, line) in lines.enumerated() {
            let lights = line.split(separator: "")
            bankY = lights.count
            for (y, light) in lights.enumerated() {
                if light == "#" {
                    on.insert(Light(x: x, y: y))
                }
            }
        }
    }

    // Simple loop
    func Part01() -> Int {
        let steps = 100
        oldOn = on
        for _ in 0..<steps {
            RunStep()
            oldOn = newOn
            newOn = Set<Light>()
        }
        return oldOn.count
    }

    func Part02() -> Int {
        // Same idea, but we need to set the corners on at the start of each step
        // Then again at the end
        let steps = 100
        oldOn = on // reset
        for _ in 0..<steps {
            StickCornersOn()
            RunStep()
            oldOn = newOn
            newOn = Set<Light>()
        }
        StickCornersOn()
        return oldOn.count
    }
    
    func StickCornersOn(){
        let corners = [[0, 0], [0, bankY - 1], [bankX - 1, 0], [bankX - 1, bankY - 1]]
        for c in corners {
            let light = Light(x: c.first!, y: c.last!)
            oldOn.insert(light)
        }
    }
    
    func PrintLights(grid: Set<Light>) {
        for x in 0..<bankX {
            var row = ""
            for y in 0..<bankY {
                let light = Light(x: x, y: y)
                if IsOn(light: light) {
                    row += "#"
                } else {
                    row += "."
                }
            }
            print(row)
        }
        print()
    }
    
    func RunStep() {
        // For each possible light, we need to check if it's on, then handle appropriately.
        for x in 0..<bankX {
            for y in 0..<bankY {
                let light = Light(x: x, y: y)
                if IsOn(light: light) {
                    HandleOnLight(light: light)
                } else {
                    HandleOffLight(light: light)
                }
            }
        }
    }
    
    func HandleOffLight(light: Light){
        let count = CountSurroundingOnLights(light: light)
        if count == 3 {
            // light turns on
            newOn.insert(light)
        }
    }
    
    func HandleOnLight(light: Light){
        let count = CountSurroundingOnLights(light: light)
        if count == 2 || count == 3 {
            // light stays on
            newOn.insert(light)
        }
        // else, light turns off simply by not turning it on in new set
    }
    
    func CountSurroundingOnLights(light: Light) -> Int {
        let surroundingDiff = [[-1,-1], [-1, 0], [-1, 1], [0, -1], [0, 1], [1, -1], [1, 0], [1, 1]]
        var count = 0
        for diff in surroundingDiff {
            let lightToCheck = Light(x: light.x + diff.first!, y: light.y + diff.last!)
            if IsOn(light: lightToCheck){
                count += 1
            }
        }
        return count
    }
    
    func IsOn(light: Light) -> Bool {
        return oldOn.contains(light)
    }
}
