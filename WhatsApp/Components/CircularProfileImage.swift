//
//  CircularProfileImage.swift
//  WhatsApp
//
//  Created by Apple on 20/11/2026.
//

import SwiftUI
import Kingfisher

struct CircularProfileImage: View{
    var profileImageUrl:String?
    let size:Sizes
    let fallbackImage:FallbackImage
    
    init(profileImageUrl: String? = nil, size: Sizes) {
        self.profileImageUrl = profileImageUrl
        self.size = size
        self.fallbackImage = .directChatImage
    }
    
    var body:some View{
        if let url = profileImageUrl{
            KFImage(URL(string: url))
                .resizable()
                .placeholder({ ProgressView()})
                .scaledToFill()
                .frame(width: size.dimension,height: size.dimension)
                .clipShape(Circle())
        }else{
            placeHolder()
        }
        
    }
    
    
    func placeHolder()-> some View{
        Image(systemName: fallbackImage.rawValue)
            .resizable()
            .scaledToFill()
            .imageScale(.medium)
            .foregroundStyle(.white)
            .padding(8)
            .background(Color.placeholder)
            .frame(width: size.dimension,height: size.dimension)
            .clipShape(Circle())
            .bold()
    }
    
}


#Preview {
    CircularProfileImage(profileImageUrl: nil,size: .large)
}

extension CircularProfileImage{
    
    init(channel:ChannelItem, size:Sizes){
        self.profileImageUrl = channel.coverImage
        self.size = size
        self.fallbackImage = FallbackImage(memberCount: channel.memberCount)
    }
    
}


extension CircularProfileImage{
    enum Sizes{
        case mini,xSmall,small,medium,large,xLarge
        case custom(value:Int)
        
        var dimension:CGFloat{
            switch self {
            case .mini:
                return 30
            case .xSmall:
                return 40
            case .small:
                return 50
            case .medium:
                return 60
            case .large:
                return 80
            case .xLarge:
                return 120
            case .custom(let value):
                return CGFloat(value)
            }
            }
    
    
    }
    
    enum FallbackImage:String{
        case directChatImage = "person.fill"
        case groupChatImage = "person.2.fill"
        
        init(memberCount:Int,){
            switch memberCount{
            case 2:
                self = .directChatImage
            default:
                self = .groupChatImage
            }
        }
    }
    
}
