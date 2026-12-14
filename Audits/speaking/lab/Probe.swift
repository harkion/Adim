import Foundation
import Speech
import AVFoundation

@main
struct Probe {
    static func main() async throws {
        let mode = CommandLine.arguments.dropFirst().first ?? "control"
        precondition(["control", "apple", "local"].contains(mode))
        for language in LearningLanguage.allCases {
            let english = language == .english
            let reference = english ? "I would like a cup of tea without sugar, please." : "Ik wil graag een kopje thee zonder suiker, alstublieft."
            let opposite = reference.replacingOccurrences(of: english ? "without" : "zonder", with: english ? "with" : "met")
            func matches(_ text: String, _ target: String) -> Bool {
                AnswerChecker.acceptsSpoken(text, phrase: Phrase(target: target, turkish: "", tip: "", alternatives: []), language: language)
            }
            for speed in ["normal", "slow040"] {
                let name = language.rawValue + "-" + speed
                let url = URL(fileURLWithPath: "Audits/session2/" + name + ".wav")
                let file = try AVAudioFile(forReading: url)
                let seconds = Double(file.length) / file.processingFormat.sampleRate
                precondition(seconds > 0)
                let start = ProcessInfo.processInfo.systemUptime
                let text: String
                switch mode {
                case "apple":
                    guard SFSpeechRecognizer.authorizationStatus() == .authorized,
                          let recognizer = SFSpeechRecognizer(locale: Locale(identifier: language.rawValue)),
                          recognizer.supportsOnDeviceRecognition, recognizer.isAvailable else {
                        print(name, "offline Apple recognition unavailable or unauthorized")
                        continue
                    }
                    let request = SFSpeechURLRecognitionRequest(url: url)
                    request.requiresOnDeviceRecognition = true
                    request.shouldReportPartialResults = false
                    let results = AsyncStream<String> { continuation in
                        let task = recognizer.recognitionTask(with: request) { result, error in
                            if let result, result.isFinal {
                                continuation.yield(result.bestTranscription.formattedString)
                                continuation.finish()
                            } else if error != nil { continuation.finish() }
                        }
                        let timer = Task {
                            try? await Task.sleep(nanoseconds: 20_000_000_000)
                            continuation.finish()
                        }
                        continuation.onTermination = { _ in task.cancel(); timer.cancel() }
                    }
                    guard let final = await results.first(where: { _ in true }) else {
                        print(name, "no final result")
                        continue
                    }
                    text = final
                case "local":
                    // Offline adapter receives one fixed sample and language, never the expected text.
                    print(name, url.path)
                    guard let line = readLine() else { fatalError("Missing local engine output") }
                    text = line
                default:
                    text = reference
                    precondition(matches(text, reference) && !matches("", reference))
                    precondition(!matches(opposite, reference) && !matches(reference, opposite))
                }
                let elapsed = ProcessInfo.processInfo.systemUptime - start
                print(mode, name, "audioSeconds", seconds, "accepted", matches(text, reference),
                      "falseAccept", matches(text, opposite), mode == "apple" ? "seconds \(elapsed)" : "")
            }
        }
    }
}
