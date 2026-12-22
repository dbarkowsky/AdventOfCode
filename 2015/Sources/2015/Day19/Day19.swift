//
//  Day19.swift
//  2015
//
//  Created by Dylan Barkowsky on 2026-12-16.
//

import Foundation
import RegexBuilder // The only way to dynamically do regex, I think.

class Day19: Day {

    var startingMolecule = ""
    var replacementMap = [String:[String]]()
    var uniqueMolecules = Set<String>()
    
    var stepsCache = [String: Int]()
    
    override init(fileName: String) {
        super.init(fileName: fileName)
        let lines = input.split(whereSeparator: \.isNewline)
        for (x, line) in lines.enumerated() {
            if x == lines.count - 1 {
                // then the next line is the final one with the starting input
                startingMolecule = String(lines[x])
                break
            } else if x < lines.count - 1{
                // It's a molecule replacement instruction
                let parts = line.split(separator: " => ")
                let key = String(parts.first!)
                let value = String(parts.last!)
                if replacementMap[key] == nil {
                    replacementMap[key] = [String]()
                }
                replacementMap[key]!.append(value)
            }
        }
    }

    // Brainstorm: Find locations of elements via regex
    // Then replace each location with each possible swap, one at a time.
    // Record result in Set as we go
    func Part01() -> Int {
        for key in replacementMap.keys {
            let regex = Regex {
                key
            }
            let matches = startingMolecule.matches(of: regex)
            for match in matches {
                for value in replacementMap[key]! {
                    var newMolecule = startingMolecule
                    newMolecule.replaceSubrange(match.startIndex..<match.endIndex, with: value)
                    uniqueMolecules.insert(newMolecule)
                }
            }
        }
        return uniqueMolecules.count
    }
    
    // A math approach that I never would have gotten without help.
    // Some elements (Ar, Rn, and Y) are only ever on the right side of the map.
    // And the replacements follow a specific pattern
        // Either 1 element becomes 2
        // 1 becomes 4 if Rn and Ar are involved. They always work like brackets (X) = RnXAr
        // 1 becomes 6 if all three are involved. Y is just a separator. There's always something on either side. e.g. ClRnXYXAr
        // and this Y pattern scales if we keep adding Ys, but 1 -> 8 is the biggest in my input
    func Part02() -> Int {
        let elements = startingMolecule.split(separator: #/(?=[A-Z])/#).map(String.init)
        
        let totalElements = elements.count
        // So, we can subtract for every one of these nothing-burger elements.
        let rnCount = elements.filter { $0 == "Rn" }.count
        let arCount = elements.filter { $0 == "Ar" }.count
        let yCount = elements.filter { $0 == "Y" }.count * 2// Two here, because it only goes in those split cases mentioned above.
        
        return totalElements - rnCount - arCount - yCount - 1 // -1 for the original "e" step.
    }

    
    // Tried this approach first, working from "e" and building up.
    // It never finished, maybe too many combinations to try.
    // Abandoned in favour of the above approach.
    
    // Brainstorm: It's a tree-walking exercise?
    // Except each node of the tree can have many child nodes.
    func Part02Try1() -> Int {
        let molecule = "e"
        // I used -1 here so the first step with "e" is actually 0 steps so far
        ExploreTimelines(molecule: molecule, steps: -1)
        return stepsCache[startingMolecule]!
    }
    
    func ExploreTimelines(molecule: String, steps: Int) {
        let newSteps = steps + 1
        
        // Is this bigger than the target molecule?
        // Then we've gone too far. It can only ever grow
        if (molecule.count > startingMolecule.count) {
            return
        }
        
        // Have we seen this molecule before? Record if fewer steps and exit otherwise.
        if stepsCache[molecule] == nil || stepsCache[molecule]! > newSteps {
            stepsCache[molecule] = newSteps
            // What if this is the original molecule?
            if (molecule == startingMolecule){
                // Also return, because we don't need to iterate past this
                return
            }
        } else if stepsCache[molecule]! <= newSteps {
            // Returning because we've already been to this stage in fewer or the same amount of steps
            return
        }
        
        // Break up molecule into its various parts
        let parts = molecule.split(separator: #/(?=[A-Z])/#)
        let stringParts = parts.map(String.init)
        // for each part
        for (index, part) in stringParts.enumerated() {
            // swap out this part with one of its downstream elements
            guard let replacements = replacementMap[part] else { continue }
            for element in replacements {
                var partsCopy = stringParts
                partsCopy[index] = element
                // Then combine and explore deeper
                let newMolecule = partsCopy.joined(separator: "")
                ExploreTimelines(molecule: newMolecule, steps: newSteps)
            }
        }
    }
    
}
