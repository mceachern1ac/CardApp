//
//  UserProfile.swift
//  CardApp
//
//  Created by Sarwat Uddin on 11/24/26.
//

import SwiftUI
import Foundation

struct UserProfile: Identifiable {
    let id = UUID()
    
    var MyCards:[CardProfile] = []
    var CollectedCards:[CardProfile] = []
    
    func saveCards() {
        if let data = try? JSONEncoder().encode(MyCards) {
            UserDefaults.standard.set(data, forKey: "savedUserCards")
        }
    }
    mutating func loadCards() {
        if let data = UserDefaults.standard.data(forKey: "savedUserCards"), let decoded = try? JSONDecoder().decode([CardProfile].self, from: data), !decoded.isEmpty {
            MyCards = decoded
        }
    }
}
