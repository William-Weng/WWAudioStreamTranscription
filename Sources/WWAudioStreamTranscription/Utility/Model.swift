//
//  Model.swift
//  WWAudioStreamTranscription
//
//  Created by William.Weng on 2026/8/18.
//

import Speech
import AVFoundation

/// 音訊串流轉文字的辨識結果
///
/// 用來封裝單一辨識結果的文字與是否為最終結果的資訊
public struct WWAudioStreamTranscriptionResult: Sendable {
    
    public let text: String
    
    public let isFinal: Bool
    
    /// 建立 WWAudioStreamTranscriptionResult 實體
    ///
    /// - Parameters:
    ///   - text: 辨識出的文字
    ///   - isFinal: 是否為最終結果
    public init(text: String, isFinal: Bool) {
        self.text = text
        self.isFinal = isFinal
    }
}
