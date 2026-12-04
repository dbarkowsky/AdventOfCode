//
//  Day14.swift
//  2015
//
//  Created by Dylan Barkowsky on 2026-12-04.
//

import Foundation

class Day14: Day {
    var reindeer = Array<Reindeer>()
    override init(fileName: String) {
        super.init(fileName: fileName)
        let lines = input.split(whereSeparator: \.isNewline)
        for line in lines {
            let words = line.split(separator: " ")
            let name = String(words[0])
            let speed = Int(words[3])!
            let flyTime = Int(words[6])!
            let restTime = Int(words[13])!
            reindeer.append(Reindeer(name: name, speed: speed, flyTime: flyTime, restTime: restTime))
        }
    }

    func Part01() -> Int {
        let totalSeconds = 2503 // 1000 for test data
        for i in 0...totalSeconds{
            for deer in reindeer {
                deer.tick(second: i)
            }
            
            // And some stuff that sets us up for part 2!
            
            // Give the leader a point as well.
            // Except ties all get a point
            let highestDistance = reindeer.max(by: {$0.distance < $1.distance } )!.distance
            let leadingDeer = reindeer.filter{ $0.distance == highestDistance }
            for deer in leadingDeer {
                deer.points += 1
            }
        }
        return reindeer.max(by: {$0.distance < $1.distance } )!.distance
    }

    // Simlar to part 1, but assign a point for every time that deer is in the lead.
    // Interested in total points instead at the end.
    func Part02() -> Int {
        // Did all the set up in part 1
        return reindeer.max(by: {$0.points < $1.points } )!.points
    }
}

class Reindeer {
    var name: String = ""
    var speed: Int = 0
    var flyTime: Int = 0
    var restTime: Int = 0
    
    var distance = 0
    var points = 0
    
    init(name: String, speed: Int, flyTime: Int, restTime: Int){
        self.name = name
        self.speed = speed
        self.flyTime = flyTime
        self.restTime = restTime
    }
    
    public func tick(second: Int) -> Void {
        // Should be able to determine if we fly or rest based on total interval.
        let interval = flyTime + restTime
        let remainder = second % interval
        if remainder < flyTime {
            // We fly
            self.distance += speed
        } else {
            // We rest
        }
    }
}
