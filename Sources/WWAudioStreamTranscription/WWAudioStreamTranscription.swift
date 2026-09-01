//
//  WWAudioStreamTranscription.swift
//  WWAudioStreamTranscription
//
//  Created by William.Weng on 2026/8/18.
//

import AVFoundation
import Speech

/// 音訊串流轉文字類別
///
/// 負責建立 SFSpeechRecognizer 與 SFSpeechAudioBufferRecognitionRequest，並透過持續傳入 PCM buffer 進行即時語音辨識
public final class WWAudioStreamTranscription {
    
    private let recognizer: SFSpeechRecognizer                      // 語音辨識器，負責實際的語音識別工作
    private let request: SFSpeechAudioBufferRecognitionRequest      // 音訊辨識請求物件
    
    private var task: SFSpeechRecognitionTask?                      // 目前的辨識任務
    
    /// 當有新的辨識結果時呼叫的回呼
    public var onResult: (@Sendable (String, Bool) -> Void)?
    
    /// 當發生錯誤時呼叫的回呼
    public var onError: (@Sendable (Error) -> Void)?
    
    /// 建立 WWAudioStreamTranscription 實體
    ///
    /// - Parameters:
    ///   - locale: 語音辨識使用的語言區域設定
    ///   - shouldReportPartialResults: 是否回報部分結果（即即時辨識結果）
    ///   - addsPunctuation: 是否自動在辨識出的文字中加入標點符號
    /// - Throws: 若該語言區域不被支援，則拋出 WWAudioStreamTranscriptionError.unsupportedLocale
    public init(locale: Locale, shouldReportPartialResults: Bool = true, addsPunctuation: Bool = true) throws {
        
        guard let recognizer = SFSpeechRecognizer(locale: locale) else {
            throw WWAudioStreamTranscriptionError.unsupportedLocale(locale)
        }
        
        self.recognizer = recognizer
        self.request = .init()
        self.request.shouldReportPartialResults = shouldReportPartialResults
        self.request.addsPunctuation = addsPunctuation
    }
}

// MARK: - Public Static API
public extension WWAudioStreamTranscription {
    
    /// 請求語音辨識授權，並回傳授權狀態
    ///
    /// - Returns: SFSpeechRecognizer 的授權狀態
    static func requestAuthorization() async -> SFSpeechRecognizerAuthorizationStatus {
        
        await withCheckedContinuation { continuation in
            SFSpeechRecognizer.requestAuthorization { status in
                continuation.resume(returning: status)
            }
        }
    }
}

// MARK: - Public API
public extension WWAudioStreamTranscription {

    /// 接收外部傳入的 PCM 音訊 buffer，並附加到辨識請求中
    ///
    /// - Parameter buffer: 要附加的音訊 buffer
    func append(buffer: AVAudioPCMBuffer) {
        request.append(buffer)
    }

    /// 啟動語音辨識 task
    ///
    /// 會建立 SFSpeechRecognitionTask，並在辨識結果更新時呼叫 onResult / onError
    /// - Throws: 若已經啟動或辨識器不可用，則拋出對應錯誤
    func start() throws {
        
        guard task == nil else { throw WWAudioStreamTranscriptionError.alreadyStarted}
        guard recognizer.isAvailable else { throw WWAudioStreamTranscriptionError.recognizerUnavailable }
        
        task = recognizer.recognitionTask(with: request) { [weak self] result, error in
            
            if let error {
                self?.onError?(error)
                return
            }
            
            guard let result else { return }
            
            let text = result.bestTranscription.formattedString
            self?.onResult?(text, result.isFinal)
        }
    }
    
    /// 結束目前辨識，保留處理已經傳入的音訊機會
    ///
    /// 會通知 request 音訊結束，並完成 task（會產出最終結果）
    func finish() {
        request.endAudio()
        task?.finish()
        task = nil
    }

    /// 立即取消目前辨識
    /// 
    /// 會通知 request 音訊結束，並取消 task（不保證產出最終結果）
    func cancel() {
        request.endAudio()
        task?.cancel()
        task = nil
    }
}

