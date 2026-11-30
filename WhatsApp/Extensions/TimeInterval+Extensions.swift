//
//  TimeInterval+Extensions.swift
//  WhatsApp
//
//  Created by Apple on 29/11/2026.
//

import Foundation

extension TimeInterval{
    static func formatDuration(_ interval: TimeInterval) -> String {
         let totalSeconds = Int(interval.rounded(.down))
         let minutes = totalSeconds / 60
         let seconds = totalSeconds % 60
         return String(format: "%d:%02d", minutes, seconds)
     }

    var minutesAndSeconds: String {
           Self.formatDuration(self)
       }
     
}
