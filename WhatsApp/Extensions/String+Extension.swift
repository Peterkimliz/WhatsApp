//
//  String+Extension.swift
//  WhatsApp
//
//  Created by Apple on 28/11/2026.
//

import Foundation
extension String{
    
    var isWhiteSpaceOrEmpty:Bool{
        return trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
}
