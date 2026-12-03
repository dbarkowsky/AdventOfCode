//
//  Day12.swift
//  2015
//
//  Created by Dylan Barkowsky on 2026-11-23.
//

import Foundation

class Day12: Day {
    
    enum RedError: Error {
        case forbiddenValue(String)
    }

    override init(fileName: String) {
        super.init(fileName: fileName)
    }

    func Part01() -> Int {
        // Super simple. Get all numbers and sum them.
        let justNumbers = input.matches(of: #/-?\d+/#).map { Int($0.output)! }
        return justNumbers.reduce(0, +)
    }

    // Only numbers if the object it's in or any of the parents don't have the value "red" as one of the properties.
    // Red can appear in an array, that's fine.
    // Confirmed that "red" only appears as values, never as keys.
    // Plan: treat this like a tree. For each node, check if it has a type of object and a child "red". If so, don't use it.
    // Note: the keys in the objects don't matter. Only the values matter.
    func Part02() -> Int {
        let data = Data(input.utf8)
        // I ended up casting as [Any]... because top level is an array and we can't guarantee what's in that top level.
        if let list = try? JSONSerialization.jsonObject(with: data)
            as? [Any]
        {
            return try! CountNoRed(item: list) // using ! here because we know it won't throw on the first one
        }
        return -1 // Failure here
    }
    
    func CountNoRed(item: Any, fromArray: Bool? = false) throws -> Int {
        var count = 0
        // Use this let...as? construction to only execute the if statement if the "item" matches that type.
        // If it doesn't match the as? _____ type, it will be nil, and the if statement won't run.
        if let arrayItem = item as? [Any] {
            for element in arrayItem
            {
                do {
                    count += try CountNoRed(item: element, fromArray: true)
                } catch {
                    // It should never actually throw here.
                    print("bad array throw!")
                }
            }
        } else if let dictItem = item as? [String: Any] {
            for element in dictItem.values
            {
                do {
                    count += try CountNoRed(item: element)
                } catch {
                    // It matters if it throws here. We just return 0 to say that we're not counting this or anything below.
                    return 0
                }
            }
        } else if let stringItem = item as? String {
            if stringItem == "red" && fromArray == false {
                throw RedError.forbiddenValue(stringItem)
            }
            // Otherwise we do nothing
        } else if let numItem = item as? Int {
            count += numItem
        } else {
            // What type is it?
            // Never actually hits this.
            print(type(of: item))
        }
        return count
    }
}
