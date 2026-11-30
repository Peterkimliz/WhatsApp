//
//  AudioRecordingService.swift
//  WhatsApp
//
//  Created by Apple on 29/11/2026.
//

import Foundation
import AVFoundation
import Combine

final class AudioRecordingService{
    
    @Published var isRecording:Bool = false
    var audioRecorder:AVAudioRecorder?
    var startTime:Date?
    var timer:AnyCancellable?
    @Published var elapseTime:TimeInterval = 0
    
    
    deinit{
        timer?.cancel()
        timer = nil
        clearAllAudioFiles()
    }
    
    @MainActor
    func startRecording(){
      // set up the session
        let audioSession = AVAudioSession.sharedInstance()
        
        do{
            
            
        try audioSession.setCategory(.playAndRecord, mode: .default)
          try audioSession.overrideOutputAudioPort(.speaker)
          try audioSession.setActive(true)
            
        }catch{
            print("Failed to set up audio session")
        }
        
        //set up where the file will be stored
        let fileManager = FileManager.default.urls(for: .documentDirectory, in: .allDomainsMask).first
        let uniqueFileName = Date().toString(format: "dd-MM-YY 'at' HH:mm:ss") + ".m4a"
        let filePathUrl = fileManager?.appendingPathComponent(uniqueFileName)
        
        ///configure audio settings
        let settings:[String:Any] = [
            AVFormatIDKey: Int( kAudioFormatMPEG4AAC),
            AVSampleRateKey: 12000,
            AVNumberOfChannelsKey: 1,
            AVEncoderAudioQualityKey: AVAudioQuality.high.rawValue
        ]
        
        do{
            audioRecorder = try AVAudioRecorder(url: filePathUrl!, settings: settings)
            audioRecorder?.record()
            isRecording = true
            startTime = Date()
            startTimer()
            
        }catch{
            print("Failed to start recording audio")
        }
        
    }
    
    
    func stopRecording (completionHandler:((_ audioUrl:URL?,_ audioDuration:TimeInterval)->())? = nil ){
        guard isRecording else{ return}
        let audioDuration = elapseTime
        audioRecorder?.stop()
        isRecording = false
        startTime = nil
        timer?.cancel()
        elapseTime = 0
        
        do{
            try AVAudioSession.sharedInstance().setActive(false)
            guard let audioUrl = audioRecorder?.url else{return}
            completionHandler?(audioUrl,audioDuration)
            audioRecorder = nil
            print("Audio recording has been successfully stoped")
        }catch{
            print("Failed to stop audio session")
        }
        
    }
    
    
    func clearAllAudioFiles(){
        print("Hello there iam called")
        let fileManager = FileManager.default
        let folder = fileManager.urls(for: .documentDirectory, in:.allDomainsMask)[0]
        let fileUrls = try? fileManager.contentsOfDirectory(at: folder, includingPropertiesForKeys: nil)
        deleteFiles(urls: fileUrls)
    }
    
    
    private func deleteFiles(urls:[URL]?){
        guard let urls = urls else {return}
        for url in urls{
            deleteFile(url: url)
        }
    }
    
    func deleteFile(url:URL?){
        guard let url = url else{return}
        do{
            try FileManager.default.removeItem(at: url)
        }catch{
            print("Failed to remove file at \(url)")
        }
    }
    
    
    private func startTimer(){
        timer = Timer.publish(every: 1, on: .main, in:.common)
            .autoconnect()
            .sink(receiveValue: {[weak self] _ in
                guard let startTime = self?.startTime else{ return}
                self?.elapseTime = Date().timeIntervalSince(startTime)
                print("Elapse time as of now is \(String(describing: self?.elapseTime))")
            })
        
    }
   
    
    
}

//
//////
////  AudioRecordingService.swift
////  WhatsApp
////
//
//import Foundation
//import AVFoundation
//import Combine
//
//final class AudioRecordingService: ObservableObject {
//
//    @Published var isRecording: Bool = false
//    @Published var elapseTime: TimeInterval = 0
//
//    private var audioRecorder: AVAudioRecorder?
//    private var startTime: Date?
//    private var timer: AnyCancellable?
//
//    private var recordingsDirectory: URL {
//        let dir = FileManager.default.temporaryDirectory
//            .appendingPathComponent("Recordings", isDirectory: true)
//        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
//        return dir
//    }
//
//    deinit {
//        timer?.cancel()
//        audioRecorder?.stop()
//    }
//
//    // MARK: - Recording
//
//    @MainActor
//    func startRecording() {
//        guard !isRecording else { return }
//
//        let audioSession = AVAudioSession.sharedInstance()
//        do {
//            try audioSession.setCategory(.playAndRecord, mode: .default, options: [.defaultToSpeaker])
//            try audioSession.setActive(true)
//        } catch {
//            print("Failed to set up audio session: \(error)")
//            return
//        }
//
//        let fileUrl = recordingsDirectory.appendingPathComponent("\(UUID().uuidString).m4a")
//
//        let settings: [String: Any] = [
//            AVFormatIDKey: Int(kAudioFormatMPEG4AAC),
//            AVSampleRateKey: 44100,
//            AVNumberOfChannelsKey: 1,
//            AVEncoderAudioQualityKey: AVAudioQuality.high.rawValue
//        ]
//
//        do {
//            let recorder = try AVAudioRecorder(url: fileUrl, settings: settings)
//            guard recorder.record() else {
//                print("Recorder failed to start")
//                return
//            }
//            audioRecorder = recorder
//            isRecording = true
//            startTime = Date()
//            elapseTime = 0
//            startTimer()
//        } catch {
//            print("Failed to start recording audio: \(error)")
//        }
//    }
//
//    @MainActor
//    func stopRecording(completionHandler: ((_ audioUrl: URL?, _ audioDuration: TimeInterval) -> Void)? = nil) {
//        guard isRecording else { return }
//
//        // Capture everything BEFORE tearing down the recorder
//        let audioUrl = audioRecorder?.url
//        let audioDuration = audioRecorder?.currentTime ?? elapseTime
//
//        audioRecorder?.stop()
//        audioRecorder = nil
//        timer?.cancel()
//        timer = nil
//        startTime = nil
//        isRecording = false
//        elapseTime = 0
//
//        do {
//            try AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
//        } catch {
//            print("Failed to deactivate audio session: \(error)")
//        }
//
//        completionHandler?(audioUrl, audioDuration)
//    }
//
//    // MARK: - File cleanup
//
//    /// Deletes only files created by this service. Call explicitly (e.g. after upload).
//    func clearAllAudioFiles() {
//        let fileUrls = try? FileManager.default.contentsOfDirectory(
//            at: recordingsDirectory,
//            includingPropertiesForKeys: nil
//        )
//        deleteFiles(urls: fileUrls)
//    }
//
//    private func deleteFiles(urls: [URL]?) {
//        guard let urls else { return }
//        urls.forEach { deleteFile(url: $0) }
//    }
//
//    func deleteFile(url: URL?) {
//        guard let url else { return }
//        do {
//            try FileManager.default.removeItem(at: url)
//        } catch {
//            print("Failed to remove file at \(url): \(error)")
//        }
//    }
//
//    // MARK: - Timer
//
//    private func startTimer() {
//        timer = Timer.publish(every: 0.25, on: .main, in: .common)
//            .autoconnect()
//            .sink { [weak self] _ in
//                guard let self, let startTime = self.startTime else { return }
//                self.elapseTime = Date().timeIntervalSince(startTime)
//            }
//    }
//}
