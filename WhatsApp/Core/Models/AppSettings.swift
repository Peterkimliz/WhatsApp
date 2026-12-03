//
//  AppSettings.swift
//  WhatsApp
//
//  Created by Apple on 01/12/2026.
//

import Foundation


struct AppSettings{
    let sbPublishable:String
    let sbSecret:String
    let supabaseUrl:String


}

extension AppSettings{
    
    init(dict:[String:Any]){
        self.sbPublishable = dict[.sbPublishable] as? String ?? ""
        self.sbSecret = dict[.sbSecret] as? String ?? ""
        self.supabaseUrl = dict[.supabaseUrl] as? String ?? ""
    }
}


extension String{
    static let sbPublishable = "sb_publishable"
    static let sbSecret = "sb_secret"
    static let supabaseUrl = "supabase_url"
}
