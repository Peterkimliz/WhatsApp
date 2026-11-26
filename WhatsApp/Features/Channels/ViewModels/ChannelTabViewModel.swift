//
//  ChannelTabViewModel.swift
//  WhatsApp
//
//  Created by Apple on 18/11/2026.
//

import Foundation
import Firebase

enum ChannellTabRoute:Hashable{
    case chat(channel:ChannelItem)
    
}

@Observable
final class ChannelTabViewModel{
    var navstack = [ChannellTabRoute]()
    
    var navigateToChatScreen:Bool = false
    var showChatPartnerPicker:Bool = false
    var newChannel:ChannelItem?
    var channels = [ChannelItem]()
    var channelsDict:[String:ChannelItem] = [:]
    let currentUser:UserItem
    
    init(_ currentUser:UserItem){
        self.currentUser = currentUser
        fetchUserChannels()
    }
    
    
    func onChannelCreation(channel:ChannelItem){
        showChatPartnerPicker = false
        newChannel = channel
        navigateToChatScreen = true
        
    }
    
    
    func fetchUserChannels(){
      FirebaseConstants.ChannelUsers.child(currentUser.id).observe(.value) {[weak self] snapshot in
            guard let dict = snapshot.value as? [String :Bool] else{return}
            dict.forEach { (key: String, value: Bool) in
                let channelId = key
                self?.fetchChannel(channelId: channelId)
            }
            
        } withCancel: { error in
            print("Error occurred while fetching  channel ids \(error.localizedDescription)")
        }
    }
    
    
    func fetchChannel(channelId:String){
        FirebaseConstants.ChannelRef.child(channelId).observe(.value) {[weak self] snapshot in
            let channelDict = snapshot.value as? [String:Any] ?? [:]
            var channel = ChannelItem(dict: channelDict)
            guard let self = self else{return}
            self.fetchChannelUsers(usersIds: channel.memberUids) {users in
                channel.members = users
                channel.members.append(self.currentUser)
                self.channelsDict[channelId] = channel
                self.reload()
            }
            
        } withCancel: { error in
            print("Error occurred while fetching  channels \(error.localizedDescription)")
        }
    }
    
    
    
    func fetchChannelUsers(usersIds:[String],completionHandler:@escaping([UserItem])->Void){
        let filteredUsers = Array(usersIds.filter {$0 != currentUser.id}.prefix(2))
        UserService.shared.fetchUsers(usersIds:filteredUsers){userNode in
        completionHandler(userNode.users)
        }
        
    }
    
    
    func reload(){
        channels = Array(channelsDict.values)
        channels.sort{$0.lastMessageTimestamp > $1.lastMessageTimestamp}
    }
    
}
