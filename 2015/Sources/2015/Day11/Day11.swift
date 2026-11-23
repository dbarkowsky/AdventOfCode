//
//  Day11.swift
//  2015
//
//  Created by Dylan Barkowsky on 2026-11-20.
//

import Foundation

class Day11: Day {
    var ogPassword = ""
    let zValue = Character("z").asciiValue
    let badLetters: Set<UInt8> = Set(["i", "o", "l"].compactMap{ Character($0).asciiValue })
    var part1Answer = ""
    
    override init(fileName: String) {
        super.init(fileName: fileName)
        if let puzzleInput = input.split(whereSeparator: \.isNewline).first {
            ogPassword = String(puzzleInput)
        }
    }

    func Part01() -> String {
        // This is easier if we view it as an array of ascii values instead...
        var currentPassword = ogPassword.compactMap(\.asciiValue)
        // Increment until found...
        while (!IsSecure(password: currentPassword)){
            currentPassword = Increment(password: currentPassword)
        }
        // Save result for part 2
        part1Answer = String(currentPassword.map { Character(UnicodeScalar($0)) })
        return part1Answer
    }

    // Find the next one
    func Part02() -> String {
        // We increment once first, otherwise it's still secure
        var currentPassword = Increment(password: part1Answer.compactMap(\.asciiValue))
        while (!IsSecure(password: currentPassword)){
            currentPassword = Increment(password: currentPassword)
        }
        return String(currentPassword.map { Character(UnicodeScalar($0)) })
    }
    
    func Increment(password: Array<UInt8>) -> Array<UInt8> {
        var incrementIndex = password.count - 1
        var workingPassword = password
        
        while true {
            // If this is already 'z', we have to change it to 'a' and then move left
            if workingPassword[incrementIndex] == zValue {
                workingPassword[incrementIndex] = Character("a").asciiValue!
                incrementIndex -= 1
            } else {
                workingPassword[incrementIndex] = workingPassword[incrementIndex] + 1
                return workingPassword
            }
        }
    }
    
    func IsSecure(password: Array<UInt8>) -> Bool {
        return HasRun(password: password) &&
            HasNoBadLetters(password: password) &&
            HasRepeatingLetters(password: password)
    }
    
    func HasRun(password: Array<UInt8>) -> Bool {
        var index1 = 0
        var index2 = 1
        var index3 = 2
                
        while index3 < password.count {
            // Had to cast to Int because the unsigned ints were underflowing!
            if Int(password[index2]) - Int(password[index1]) == 1 && Int(password[index3]) - Int(password[index2]) == 1 {
                return true
            }

            index1 += 1
            index2 += 1
            index3 += 1
        }
        
        return false
    }
    
    // Probably unnecessary if we just never increment to this...
    func HasNoBadLetters(password: Array<UInt8>) -> Bool {
        for letter in badLetters {
            if password.contains(letter) {
                return false
            }
        }
        return true
    }
    
    // Got stuck here because I didn't read all the words.
    // It wants TWO DIFFERENT pairs with NO OVERLAP
    func HasRepeatingLetters(password: Array<UInt8>) -> Bool {
        var index1 = 0
        var index2 = 1
        
        var firstPairAscii: UInt8? = nil
        
        while index2 < password.count {
            // If double found
            if password[password.index(password.startIndex, offsetBy: index1)] == password[password.index(password.startIndex, offsetBy: index2)]{
                // Is this the first double?
                if firstPairAscii == nil {
                    firstPairAscii = password[password.index(password.startIndex, offsetBy: index1)]
                } else if firstPairAscii == password[password.index(password.startIndex, offsetBy: index1)] {
                    // Then this is the same letter, and we don't need it. Do nothing.
                } else {
                    // This must be the second one we've found, and it's a different character.
                    return true
                }
            }
            index1 += 1
            index2 += 1
        }
        
        return false
    }
}
