import SwiftUI

@main
struct SensiLensApp: App {
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding = false
    @AppStorage("hasSetInitialProfile") private var hasSetInitialProfile = false
    @State private var isActive = false

    var body: some Scene {
        WindowGroup {
            ZStack {
                if !isActive {
                    SplashScreenView(isActive: $isActive)
                } else if !hasCompletedOnboarding {
                    OnboardingView(isOnboardingComplete: $hasCompletedOnboarding)
                } else if !hasSetInitialProfile {
                    ProfileView(isInitialSetup: true, onFinishSetup: {
                        hasSetInitialProfile = true
                    })
                } else {
                    ContentView()
                }
            }
        }
    }
}

struct OffWhiteBackgroundModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .background(Color.offWhite.edgesIgnoringSafeArea(.all))
    }
}

extension View {
    func offWhiteBackground() -> some View {
        self.modifier(OffWhiteBackgroundModifier())
    }
}

extension Color {
    static let offWhite = Color(red: 249/255, green: 244/255, blue: 244/255)
    static let darkBlue = Color(red: 0/255, green: 20/255, blue: 32/255)
}

