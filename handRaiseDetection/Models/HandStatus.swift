//
//  handStatus.swift
//  handRaiseDetection
//
//  Created by Akash Yadav on 19/11/25.
//


import Foundation

enum HandStatus: String {
    case none        = "No hand detected"
    case leftRaised  = "Left hand raised"
    case rightRaised = "Right hand raised"
    case bothRaised  = "Both hands raised"
}
