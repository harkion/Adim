import Foundation

enum OfflineTeacher {
    static let questions = ["Bu ifadeyi açıkla", "Aklımda nasıl tutarım?", "Bana küçük bir soru sor", "Kelimeleri ayıralım", "Nerede kullanırım?", "Nasıl çalışmalıyım?", "Biraz zorlanıyorum", "Dinleyerek çalışalım", "Bugün ne tekrar edeyim?"]
    static func reply(to question: String, phrase: Phrase, language: LearningLanguage) -> String {
        let text = question.folding(options: [.caseInsensitive, .diacriticInsensitive], locale: Locale(identifier: "tr_TR")).replacingOccurrences(of: "ı", with: "i")
        if text.contains("zor") || text.contains("yapam") {
            return "Zorlanman çok doğal. Bugün tek bir ifade yeter. Önce dinle, sonra istersen yavaşça tekrar et. Ara vermek de öğrenmenin bir parçası."
        }
        if text.contains("aklim") || text.contains("unut") || text.contains("hatir") {
            return "\(phrase.memoryCue)\n\nResme bak, ‘\(phrase.target)’ de, sonra yazıyı kapatıp hatırla. Birkaç dakika sonra tekrar dene."
        }
        if text.contains("kelime") || text.contains("ayir") {
            return "İfadeyi küçük parçalara ayıralım:\n\(phrase.target.split(separator: " ").joined(separator: "  ·  "))\n\nBütünü: \(phrase.turkish)\n\n\(phrase.tip)\n\nKelimeler her zaman Türkçeyle bire bir eşleşmez."
        }
        if text.contains("nerede") || text.contains("kullan") { return "\(phrase.memoryCue)\n\nBu durumu zihninde canlandır ve ‘\(phrase.target)’ de. Anlamı: \(phrase.turkish)" }
        if text.contains("dinle") || text.contains("ses") { return "Üstteki hoparlöre dokun. Bir kez sadece dinle, ikinci kez birlikte söyle. İstersen Ayarlar’dan okuma hızını azaltabilirsin. Türkçe isimler Türkçe sesle okunur." }
        if text.contains("tekrar") { return "Bugün ‘\(phrase.target)’ ifadesini tekrar edelim. Anlamını hatırla, sesli söyle, sonra bakmadan yaz. Yarın bir kez daha dön. Çok tekrar yerine aralıklı tekrar deneyelim." }
        if text.contains("calis") { return "Üç küçük adım: 1. Resimle anlamı eşleştir. 2. Dinle ve tekrar et. 3. Bakmadan yaz. Filiz’le ders bölümünde bunları birlikte yapabiliriz." }
        if text.contains("acikla") || question.localizedCaseInsensitiveContains(phrase.target) {
            return "\(phrase.target) → \(phrase.turkish)\n\n\(phrase.tip)"
        }
        return "Çevrim dışıyken hazır ders açıklamaları ve küçük sorularla yardımcı olabilirim. Serbest bir soruyu güvenilir biçimde yorumlayamam. Yukarıdaki konulardan birini seçebilir veya çevrim içi öğretmeni açabilirsin."
    }
}
