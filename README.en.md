[English](./README.en.md) | [正體中文](./README.md)

# [WWAudioStreamTranscription](https://swiftpackageindex.com/William-Weng)

[![Swift-5.10](https://img.shields.io/badge/Swift-5.10-orange.svg)](https://developer.apple.com/swift/)
[![iOS-17.0](https://img.shields.io/badge/iOS-17.0-pink.svg?style=flat)](https://developer.apple.com/swift/)
![TAG](https://img.shields.io/github/v/tag/William-Weng/WWAudioStreamTranscription)
![SPM](https://img.shields.io/badge/SPM-supported-brightgreen.svg)
[![LICENSE](https://img.shields.io/badge/LICENSE-MIT-yellow.svg?style=flat)](https://developer.apple.com/swift/)

`WWAudioStreamTranscription` is a real-time audio stream transcription component built on top of Apple’s Speech framework.
It allows you to continuously provide `AVAudioPCMBuffer` instances and receive both partial and final transcription results as recognition progresses.

## ✨ Features

- **Streaming recognition**: Continuously receives PCM buffers and transcribes them in real time
- **Real-time callbacks**: Uses the `onResult` callback to deliver partial and final transcription results
- **Error handling**: Uses the `onError` callback to provide a unified way to handle recognition errors
- **Multiple language support**: Specify a `Locale` to perform speech recognition for different languages
- **Lightweight wrapper**: Exposes only the necessary APIs, making it easy to integrate into different audio pipelines

## 📦 Installation

### Using Swift Package Manager

In Xcode, select:

`File` → `Add Package Dependencies...`

Then enter the package repository URL, select the version you want to use, and add the package to your app target.

If this is a local package, you can also select:

`File` → `Add Package Dependencies...` → `Add Local...`

## 🧠 Use Cases

- **Real-time voice input**: Convert microphone input into text in real time
- **Call recording transcription**: Generate live captions with an audio capture pipeline
- **Voice command recognition**: Continuously listen for and recognize specific commands
- **Live video captions**: Generate captions from a real-time audio stream

## 🏗️ Public API

| API | Description |
| --- | --- |
| `requestAuthorization()` | Requests speech recognition authorization. |
| `init(locale:shouldReportPartialResults:addsPunctuation:)` | Creates a `WWAudioStreamTranscription` instance. |
| `append(_:)` | Receives an external PCM audio buffer and appends it to the recognition request. |
| `start()` | Starts the speech recognition task. |
| `finish()` | Finishes the current recognition task while allowing already submitted audio to be processed. |
| `cancel()` | Immediately cancels the current recognition task. |

## 📌 Public Properties

| Name | Declaration | Description |
| --- | --- | --- |
| `onResult` | `onResult: (@Sendable (String, Bool) -> Void)?` | A callback invoked whenever a new transcription result is available. |
| `onError` | `onError: (@Sendable (Error) -> Void)?` | A callback invoked when an error occurs. |

## ⚠️ Important Notes

- **Permissions**: Request speech recognition and microphone permissions before use
- **Language support**: Not every `Locale` supports on-device or online recognition, so verify support beforehand
- **Thread safety**: `onResult` and `onError` may be called on a background thread; dispatch UI updates to the `MainActor`
- **Single task**: A single `WWAudioStreamTranscription` instance can have only one active recognition task at a time

## 🧩 Related Types

- `WWAudioStreamTranscriptionResult`: Encapsulates the recognized text and whether the result is final
- `WWAudioStreamTranscriptionError`: Describes errors that may occur during transcription

## 🧪 [Simple Example](https://github.com/William-Weng/RealTimeSpeechToText)

```swift
private extension SpeechViewModel {
    
    func createAudioPipeline() throws {
        
        let transcription = try WWAudioStreamTranscription(locale: locale)
        
        transcription.onResult = { [weak self] text, isFinal in
            
            Task { @MainActor in
                self?.text = text
                if isFinal { self?.isRecording = false }
            }
        }
        
        transcription.onError = { [weak self] error in
            
            Task { @MainActor in
                self?.errorMessage = error.localizedDescription
                self?.stop()
            }
        }
        
        let microphone = WWMicrophoneInput { [weak transcription] buffer in
            transcription?.append(buffer: buffer)
        }
        
        try microphone.configure()
        try transcription.start()
        try microphone.start()
        
        self.transcription = transcription
        self.microphoneInput = microphone
    }
}
```
