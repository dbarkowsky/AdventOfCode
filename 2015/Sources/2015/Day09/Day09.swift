//
//  Day09.swift
//  2015
//
//  Created by Dylan Barkowsky on 2026-11-06.
//

import Foundation

class Day09: Day {
    // An adjacency list, tracking distances to connecting nodes (towns). Only immediate connections.
    // A dictionary of dictionaries
    // It's convenient that every town seems to connect to every other town!
    var map = [String: [String: Int]]()

    override init(fileName: String) {
        super.init(fileName: fileName)
        // Break up input
        // Originally, I used .split(separator: "\r\n"), but that didn't work on Mac. Caused headaches.
        let list = input.split(whereSeparator: \.isNewline)

        for line in list {
            let parts = line.split(separator: " = ")
            if let distance = Int(parts[1]) {
                let places = parts[0].split(separator: " to ")
                // Add them to our map
                AddToMap(places: places, distance: distance)
            } else {
                print("Bad Number", parts[1])
            }
            print(map)
        }
    }

    func AddToMap(places: [Substring], distance: Int) {
        // Only ever two places
        let place1 = String(places[0])
        let place2 = String(places[1])
        // Add place2 to place1's connections
        map[place1, default: [:]][place2] = distance

        // Add place1 to place2's connections
        map[place2, default: [:]][place1] = distance
    }

    // Added direction so we could also use this for part 2
    func BuildTree(startingLocation: String, unvisitedLocations: Set<String>, direction: String = "min") -> Int {
        // Mark this location as visited.
        var localUnvisitedLocations = unvisitedLocations
        localUnvisitedLocations.remove(startingLocation)
        // If there aren't any unvisited locations, return.
        if localUnvisitedLocations.count == 0 {
            return 0 // No distance added.
        }
        
        // Different setup depending on finding min or max distance
        var record = 0
        if direction == "min" {
            record = Int.max
        } else if direction == "max" {
            record = Int.min
        } else {
            print("Whoops. Invalid direction in direction setup")
            print(direction)
        }
        
        // Repeat this process for each child, keeping only the shortest path from here down
        for location in localUnvisitedLocations {
            let distanceFromStartToHere = map[startingLocation]![location]! // from this local starting node to the current node
            let distanceBelow = BuildTree(startingLocation: location, unvisitedLocations: localUnvisitedLocations, direction: direction) // everything past this. A recursive solution.
            let totalDistance = distanceFromStartToHere + distanceBelow
            // Only keep the biggest or smallest depending on settings.
            if direction == "min"{
                if totalDistance < record {
                    record = totalDistance
                }
            } else if direction == "max" {
                if totalDistance > record {
                    record = totalDistance
                }
            } else {
                print("Whoops. Invalid direction in for loop")
                print(direction)
            }
        }
        return record
    }

    func Part01() {
        // For each location, we're going to build a tree, where each child level is the remaining unvisited locations.
        // Why each location? Because we can't guarantee which one will be at the end/beginning of a journey.
        let locations = Set<String>(map.keys)
        var min = Int.max
        for current in locations {
            var unvisited = Set<String>(map.keys)
            unvisited.remove(current)
            let distance = BuildTree(startingLocation: current, unvisitedLocations: unvisited)
            if distance < min {
                min = distance
            }
        }
        // Answer should be which path on the tree had the lowest collective weight between nodes.
        print(min)
    }

    // Same as Part01, but reworked to find the max.
    func Part02() {
        let locations = Set<String>(map.keys)
        var max = Int.min
        for current in locations {
            var unvisited = Set<String>(map.keys)
            unvisited.remove(current)
            let distance = BuildTree(startingLocation: current, unvisitedLocations: unvisited, direction: "max")
            if distance > max {
                max = distance
            }
        }
        print(max)
    }
}
