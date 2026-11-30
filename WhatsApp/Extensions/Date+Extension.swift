//
//  Date+Extension.swift
//  WhatsApp
//
//  Created by Apple on 20/11/2026.
//

import Foundation


extension Date{
    
    var dateOrTimeFormat:String{
        let calender = Calendar.current
        let dateFormatter = DateFormatter()
        dateFormatter.locale = Locale(identifier: "en_US_POSIX")
        
        if calender.isDateInToday(self){
            
            dateFormatter.dateFormat = "h:mm a"
            
           return dateFormatter.string(from: self)
        }else if calender.isDateInYesterday(self){
           return "Yesterday"
        }else{
            dateFormatter.dateFormat = "MM/dd/yy"
            return dateFormatter.string(from: self)
        }
        
    }
    
    var timeFormat:String {
        let dateFormatter = DateFormatter()
        dateFormatter.locale = Locale(identifier: "en_US_POSIX")
        dateFormatter.dateFormat = "h:mm a"
        return dateFormatter.string(from: self)
    }
    
    func toString(format:String)->String {
        let dateFormatter = DateFormatter()
        dateFormatter.locale = Locale(identifier: "en_US_POSIX")
        dateFormatter.dateFormat = format
        return dateFormatter.string(from: self)
    }
    
}

