import SwiftUI

struct ContentView: View {
    var body: some View {
        Group {
            if #available(iOS 18.0, *) {
                TabView {
                    Tab("Scanner", systemImage: "text.viewfinder") {
                        ScannerView()
                    }
                    
                    Tab("History", systemImage: "clock") {
                        HistoryView()
                    }
                    
                    Tab("Profile", systemImage: "person.crop.circle") {
                        ProfileView()
                    }
                }
            } else {
                TabView {
                    ScannerView()
                        .tabItem {
                            Label("Scanner", systemImage: "text.viewfinder")
                        }
                    
                    HistoryView()
                        .tabItem {
                            Label("History", systemImage: "clock")
                        }
                    
                    ProfileView()
                        .tabItem {
                            Label("Profile", systemImage: "person.crop.circle")
                        }
                }
            }
        }
        .tint(.darkBlue)
        .offWhiteBackground()
    }
}
