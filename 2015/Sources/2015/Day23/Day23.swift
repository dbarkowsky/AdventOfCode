//
//  Day23.swift
//  2015
//
//  Created by Dylan Barkowsky on 2026-12-30.
//

import Foundation

class Day23: Day {
    var instructions = [String]()
    override init(fileName: String) {
        super.init(fileName: fileName)
        let lines = input.split(whereSeparator: \.isNewline)
        for (_, line) in lines.enumerated() {
            instructions.append(String(line.replacing(",", with: "")))
        }
    }

    var currentIndex = 0
    var a = 0
    var b = 0

    // Process instructions, get b value after it goes out of bounds
    func Part01() -> Int {
        while currentIndex >= 0 && currentIndex < instructions.count {
            Process(instruction: instructions[currentIndex])
        }
        return b
    }

    // Seems almost too easy, almost as if I'm being distracted...
    func Part02() -> Int {
        currentIndex = 0
        a = 1
        b = 0
        while currentIndex >= 0 && currentIndex < instructions.count {
            Process(instruction: instructions[currentIndex])
        }
        return b
    }

    func Process(instruction: String) {
        let parts = instruction.split(separator: " ")
        let type = parts[0]
        switch type {
        case "hlf":
            let register = parts[1]
            if register == "a" {
                a /= 2
            } else {
                b /= 2
            }
            currentIndex += 1
            return
        case "tpl":
            let register = parts[1]
            if register == "a" {
                a *= 3
            } else {
                b *= 3
            }
            currentIndex += 1
            return
        case "inc":
            let register = parts[1]
            if register == "a" {
                a += 1
            } else {
                b += 1
            }
            currentIndex += 1
            return
        case "jmp":
            let offset = Int(parts[1])!
            currentIndex += offset
            return
        case "jie":
            let register = parts[1]
            let offset = Int(parts[2])!
            let value = register == "a" ? a : b
            if value % 2 == 0 {
                currentIndex += offset
            } else {
                currentIndex += 1
            }
            return
        case "jio":
            let register = parts[1]
            let offset = Int(parts[2])!
            let value = register == "a" ? a : b
            if value == 1 {
                currentIndex += offset
            } else {
                currentIndex += 1
            }
            return
        default:
            break
        }
    }
}
