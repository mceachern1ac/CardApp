//
//  CardProfile.swift
//  CardApp
//
//  Created by Sarwat Uddin on 11/24/26.
//

import SwiftUI
import Foundation

struct CardProfile: Identifiable, Codable, Equatable {
    var id = UUID()
    var userName : String = ""
    var userBio : String = ""
    var cardTitle : String = ""
    //let characterProfile: Optional? = nil
   // let cardLocation : String = ""
    var tagList : CardTagList? = nil
    var cardFlipped : Bool = false
    var cardColor : Int = 0
    var socialLinks : String = ""
    
    }

