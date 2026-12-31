import SwiftUI
import UIKit

final class FrameRateKeeper: NSObject {
    static let shared = FrameRateKeeper()
    var link: CADisplayLink?
    @objc func tick() {}
}

@main
struct GaotieSimApp: App {
    init() {
        UIApplication.shared.isIdleTimerDisabled = true
        let link = CADisplayLink(target: FrameRateKeeper.shared, selector: #selector(FrameRateKeeper.tick))
        if #available(iOS 15.0, *) {
            link.preferredFrameRateRange = CAFrameRateRange(minimum: 80, maximum: 120, preferred: 120)
        } else {
            link.preferredFramesPerSecond = 120
        }
        link.add(to: .main, forMode: .common)
        FrameRateKeeper.shared.link = link
    }
    var body: some Scene {
        WindowGroup {
            ContentView()
                .statusBarHidden(true)
                .persistentSystemOverlays(.hidden)
        }
    }
}
