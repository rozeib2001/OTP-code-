import SwiftUI
import UIKit   // فقط لو حابة تبقي AppDelegate

final class AppDelegate: UIResponder, UIApplicationDelegate {
    func application(_ application: UIApplication,
                     didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil) -> Bool {
        // 🔹 لا Firebase هنا
        print("✅ App launched (no Firebase)")
        return true
    }
}

@main
struct EmolodyApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    @State private var showSplash = true

    var body: some Scene {
        WindowGroup {
            NavigationStack {
                if showSplash {
                    SplashView {
                        withAnimation { showSplash = false }
                    }
                } else {
                    EnterPhoneNumberView { _ in }
                }
            }
        }
    }
}
