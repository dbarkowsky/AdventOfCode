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

    func BuildTree(startingLocation: String, unvisitedLocations: Set<String>, distanceSoFar: Int = 0) -> Int {
        // Mark this location as visited.
        var localUnvisitedLocations = unvisitedLocations
        localUnvisitedLocations.remove(startingLocation)
        // If there aren't any unvisited locations, return.
        if localUnvisitedLocations.count == 0 {
            return 0 // No distance added.
        }
        // Repeat this process for each child, keeping only the shortest path from here down
        var min = Int.max
        for location in localUnvisitedLocations {
            let distanceFromStartToHere = map[startingLocation]![location]!
            let distanceBelow = BuildTree(startingLocation: location, unvisitedLocations: localUnvisitedLocations)
            print(distanceFromStartToHere, distanceBelow)
            let totalDistance = distanceFromStartToHere + distanceBelow
            if totalDistance < min {
                min = totalDistance
            }
        }
        return min
    }

    func Part01() {
        // For each location, we're going to build a tree, where each child level is the remaining unvisited locations.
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
        print(min)
    }

    func Part02() {

    }
}
