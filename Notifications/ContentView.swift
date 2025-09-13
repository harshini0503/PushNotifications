import SwiftUI

struct ContentView: View {
    var body: some View {
        let config = NotificationOnboardingConfig(
            title: "Stay Connected with\nPush Notification",
            content: "Notifications are sent out to keep the users updated",
            notificationTitle: "Hello Harshini",
            notificationContent: "There is a Tollywood night near San Jose would you like to take a look at it",
            primaryButtonTitle: "Continue",
            secondaryButtonTitle: "Ask me Later",
            // set these to your asset names (or leave nil to use color bg)
            backgroundAssetName: "AppBG",
            overlayAssetName: "Decor"
        )

        NotificationOnboarding(config: config) {
            Image(systemName: "applelogo")
                .font(.title2)
                .foregroundStyle(.background)
                .frame(width: 40, height: 40)
                .background(.primary)
                .clipShape(RoundedRectangle(cornerRadius: 12))
        } onPermissionChange: { isApproved in
            print("Permission:", isApproved)
        } onPrimaryButtonTap: {
            print("primary Tap")
        } onSecondaryButtonTap: {
            print("secondary Tap")
        }
        .padding()
    }
}

#Preview {
    ContentView()
}
