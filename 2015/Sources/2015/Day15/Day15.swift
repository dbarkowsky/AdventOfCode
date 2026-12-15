//
//  Day15.swift
//  2015
//
//  Created by Dylan Barkowsky on 2026-12-10.
//

import Foundation

class Day15: Day {
    var ingredientValues = Array<Array<Int>>()
    let MAX_INGREDIENTS = 100

    override init(fileName: String) {
        super.init(fileName: fileName)
        let lines = input.split(whereSeparator: \.isNewline)
        for (lineIndex, line) in lines.enumerated() {
            ingredientValues.append(Array<Int>())
            let junkAndValues = line.split(separator: ": ")
            let values = junkAndValues[1]
            let parts = values.replacingOccurrences(of: ",", with: "").split(separator: " ")
//            print(ingredientValues)
            // Then every second part is a number
            for (partIndex, part) in parts.enumerated() {
                if (partIndex % 2 == 0) {
                    continue
                }
//                print(part)
                ingredientValues[lineIndex].append(Int(part)!)
            }
        }
    }
    
    let PropertyMap = [
        "CAPACITY": 0,
        "DURABILITY": 1,
        "FLAVOUR": 2,
        "TEXTURE": 3,
        "CALORIES": 4,
    ]

    // Find the best scoring recipe, given the restriction of 100 total ingredient units
    func Part01() -> Int {
//        print(ingredientValues)
        // I start with no ingredients so that the first one has the full 100 to work with.
        // If there was a requirement to use all ingredients, we could also do 1,1,1,1
        let quantities = AddIngredient(ingredientNum: 0, quantities: [0,0,0,0])
        
        return GetAllScores(quantities: quantities)
    }

   
    func Part02() -> Int {
        return 0
    }
    
    // Trying to abstract the ingredient loop...
    func AddIngredient(ingredientNum: Int, quantities: Array<Int>) -> Array<Int> {
        let totalSoFar = quantities.reduce(0, +)
        // Is this the last ingredient?
        if ingredientNum == ingredientValues.count - 1 {
            // Then we only add the remaining amount to the quantities...
            var finalQuantities = quantities
            let ingredientAmount = MAX_INGREDIENTS - totalSoFar
            finalQuantities[ingredientNum] = ingredientAmount
            return finalQuantities
        } else {
            // Not the last ingredient, we need to loop through total max, and recursively call next ingredient
            var max = Int.min
            let remainingIngredients = MAX_INGREDIENTS - totalSoFar
            var bestQuantity = Array<Int>()
            // +1 because otherwise not inclusive
            for amount in 0...remainingIngredients + 1 {
                var passedQuantities = quantities
                passedQuantities[ingredientNum] = amount
                // The recursive call should only give us the best-case scenario given the quantities already established
                let receivedQuantities = AddIngredient(ingredientNum: ingredientNum + 1, quantities: passedQuantities)
                let score = GetAllScores(quantities: receivedQuantities)
                if score > max {
                    max = score
                    bestQuantity = receivedQuantities
                }
            }

            return bestQuantity
        }
    }
    
    func GetAllScores(quantities: Array<Int>) -> Int {
        let capacity = (GetScoreForProperty(quantities: quantities, property: PropertyMap["CAPACITY"]!))
        if capacity < 0 {return 0}
        let durability = (GetScoreForProperty(quantities: quantities, property: PropertyMap["DURABILITY"]!))
        if durability < 0 {return 0}
        let flavour = (GetScoreForProperty(quantities: quantities, property: PropertyMap["FLAVOUR"]!))
        if flavour < 0 {return 0}
        let texture = (GetScoreForProperty(quantities: quantities, property: PropertyMap["TEXTURE"]!))
        if texture < 0 {return 0}
        return capacity * durability * flavour * texture
    }
    
    // Get score for one property, given an array of quantities of ingredients.
    // Array is in same order as ingredient values.
    func GetScoreForProperty(quantities: Array<Int>, property: Int) -> Int {
        var total = 0
        for (index, ingredient) in ingredientValues.enumerated() {
            total += ingredient[property] * quantities[index]
        }
        return total
    }
}
