import SwiftUI

struct OnboardingView: View {
    @Binding var isOnboardingComplete: Bool
    @State private var currentPage = 0
    
    
    var body: some View {
        ZStack {
            Color.offWhite.ignoresSafeArea()
            
            TabView(selection: $currentPage) {
                OnboardingScreen(
                    imageName: "Story",
                    title: "Discover Your Story",
                    description: """
                    Every ingredient has a story. 
                    Let’s uncover what it means for you.
                    """
                ).tag(0)
                
                OnboardingScreen(
                    imageName: "Uncover",
                    title: "Uncover Your Touch",
                    description: "From hidden additives to unfamiliar names—understand what truly belongs on your plate."
                ).tag(1)
                
                OnboardingScreen(
                    imageName: "Embrace",
                    title: "Embrace Your Comfort",
                    description: "Ready to feel at ease with every bite? Begin your journey to confident decisions."
                ).tag(2)
            }
            .tabViewStyle(PageTabViewStyle())
            
            VStack {
                Spacer()
                if currentPage == 2 {
                    Button(action: {
                        isOnboardingComplete = true
                    }) {
                        Text("Get Started")
                            .font(.headline)
                            .foregroundColor(.white)
                            .padding()
                            .frame(maxWidth: .infinity)
                            .background(Color.darkBlue)
                            .cornerRadius(15)
                            .padding(.horizontal)
                    }
                    .transition(.opacity)
                    .padding(.bottom, 40)
                } else {
                    Button(action: {
                        withAnimation {
                            currentPage += 1
                        }
                    }) {
                        Image("arrow")
                            .resizable()
//                            .scaledToFit()
                            .frame(height: 20)
                            .frame(width: 25)
                            .padding(25)
                            .frame(maxWidth: 60)
                            .background(Color.darkBlue)
                            .clipShape(Circle())
                            .padding(.leading, 0)
                    }.padding(.bottom, 40)
                }
            }
        }
    }
}

struct OnboardingScreen: View {
    let imageName: String
    let title: String
    let description: String
    
    var body: some View {
        VStack(spacing: 30) {
            Spacer()
            
            Text(title)
                .font(.title)
                .fontWeight(.semibold)
                .foregroundColor(.darkBlue)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
            
            Spacer()
            
            Image(imageName)
                .resizable()
                .scaledToFit()
                .frame(height: 250)
                .clipShape(RoundedRectangle(cornerRadius: 20))
            
            Spacer()
            
            Text(description)
                .font(.body)
                .foregroundColor(.darkBlue)
                .padding(.horizontal, 40)
            
            Spacer()
            Spacer()
        }
        .background(Color.offWhite.ignoresSafeArea())
    }
}

struct OnboardingView_Previews: PreviewProvider {
    static var previews: some View {
        OnboardingView(isOnboardingComplete: .constant(false))
    }
}
