//
//  Error.swift
//  WWAudioStreamTranscription
//
//  Created by William.Weng on 2026/8/18.
//

import Foundation

/// 音訊串流轉文字相關的錯誤類型
public enum WWAudioStreamTranscriptionError: LocalizedError {
    
    case unsupportedLocale(Locale)  // 指定的語言區域不被語音辨識支援
    case recognizerUnavailable      // 語音辨識器目前不可用
    case alreadyStarted             // 轉寫已經啟動，無法再次啟動
    
    /// 錯誤的描述文字
    public var errorDescription: String? {
        
        switch self {
        case .unsupportedLocale(let locale): "Unsupported speech recognition locale: \(locale.identifier)"
        case .recognizerUnavailable: "Speech recognizer is unavailable."
        case .alreadyStarted: "Speech transcription has already started." }
    }
}
