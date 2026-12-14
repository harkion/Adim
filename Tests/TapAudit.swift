import XCTest

@MainActor final class TapAudit: XCTestCase {
    let app = XCUIApplication()
    func tap(_ name: String) {
        let button = app.buttons[name].firstMatch
        XCTAssertTrue(button.waitForExistence(timeout: 5), name)
        for _ in 0..<4 where !button.isHittable { app.swipeUp() }
        XCTAssertTrue(button.isHittable, name)
        button.tap()
    }
    func shot(_ name: String) {
        let a = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        a.name = name
        a.lifetime = .keepAlways
        add(a)
    }
    func launch(_ lang: String) {
        continueAfterFailure = false
        app.launchArguments = ["-onboarded","YES","-language",lang,"-animationsEnabled","NO"]
        XCUIDevice.shared.orientation = lang == "en-GB" ? .landscapeLeft : .portrait
        app.launch()
    }
    func testTabs() {
        launch("nl-NL")
        for tab in ["Öğretmenim","Kartlar","Hikâyeler","Gelişimim","Ayarlar","Öğren"] {
            tap(tab)
            XCTAssertTrue(app.buttons[tab].firstMatch.isSelected)
            shot(tab)
            if tab == "Kartlar" {
                tap("Eşleştirmeye başla")
                shot("cards")
                tap("Ara ver")
            }
        }
        tap("Devam et")
        shot("lesson")
    }
    func testDutch() {
        launch("nl-NL")
        tap("Hikâyeler")
        tap("story-nl-NL:A1:introductions")
        tap("translation-0")
        XCTAssertTrue(app.staticTexts["Merhaba! Benim adım Katya."].waitForExistence(timeout: 3))
        shot("Dutch")
        tap("translation-0")
        XCTAssertFalse(app.staticTexts["Merhaba! Benim adım Katya."].exists)
        tap("Kapat")
    }
    func testEnglish() {
        launch("en-GB")
        tap("Hikâyeler")
        let story = app.buttons["story-en-GB:A1:library"]
        for _ in 0..<12 where !story.isHittable { app.swipeUp(velocity: .slow) }
        tap("story-en-GB:A1:library")
        tap("translation-0")
        XCTAssertTrue(app.staticTexts["Kedilerle ilgili bir çocuk kitabı arıyorum."].waitForExistence(timeout: 3))
        shot("English")
        for _ in 0..<3 { tap("Devam et") }
        XCTAssertFalse(app.buttons["translation-0"].exists)
        tap("Kediler")
        tap("Devam et")
        XCTAssertFalse(app.staticTexts["Kitap iki hafta sizde kalabilir."].exists)
        tap("Şu an dinleyemiyorum · okuyarak kur")
        for word in ["You","can","keep","it","for","two","weeks."] { tap(word) }
        tap("Sırayı değiştir")
        tap("You: arkaya taşı")
        tap("You: öne taşı")
        tap("Bitti")
        shot("long answer")
        tap("Kontrol et")
        tap("Devam et")
        tap("translation-4")
        XCTAssertTrue(app.staticTexts["Kitap iki hafta sizde kalabilir."].waitForExistence(timeout: 3))
    }
}
