import SwiftUI
import UserNotifications

struct NotificationOnboardingConfig {
    var title: String
    var content: String
    // Properties
    var notificationTitle: String
    var notificationContent: String
    var primaryButtonTitle: String
    var secondaryButtonTitle: String

    // Optional background/overlay images (from Assets.xcassets)
    var backgroundAssetName: String? = nil   // e.g. "AppBG"
    var overlayAssetName: String? = nil      // e.g. "Decor"
}

struct NotificationOnboarding<NotificationLogo: View>: View {
    var config: NotificationOnboardingConfig
    @ViewBuilder var notificationLogo: NotificationLogo
    var onPermissionChange: (_ isApproved: Bool) -> ()
    var onPrimaryButtonTap: () -> ()
    var onSecondaryButtonTap: () -> ()
    
    // View Properties
    @State private var animateNotification: Bool = false
    @State private var loopContinues: Bool = true
    @State private var dimBackground: Bool = false
    @State private var authorization: UNAuthorizationStatus = .notDetermined
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.openURL) private var openURL

    var body: some View {
        ZStack {
            // BACKGROUND (image if provided; otherwise color)
            backgroundLayer
                .ignoresSafeArea()
                .overlay(Color.black.opacity(dimBackground ? 0.25 : 0)) // dim only the bg if needed

            // CONTENT
            VStack(spacing: 0) {
                iPhonePreview()
                    .padding(.top, 15)

                VStack(spacing: 20) {
                    Text(config.title)
                        .font(.largeTitle.bold())
                        .multilineTextAlignment(.center)
                        .lineLimit(2)
                        .fixedSize(horizontal: false, vertical: true)
                    
                    Text(config.content)
                        .font(.callout)
                        .foregroundStyle(.gray)
                        .multilineTextAlignment(.center)
                        .lineLimit(3)
                        .fixedSize(horizontal: false, vertical: true)
                    
                    Spacer(minLength: 0)
                    
                    // Primary button
                    Button {
                    if authorization == .authorized {
                        onPrimaryButtonTap()
                    } else if authorization == .denied {
                        if let settingsURL = URL(string: UIApplication.openNotificationSettingsURLString) {
                            openURL(settingsURL)
                        }
                    } else {
                        askNotificationPermission()
                    }
                } label: {
                    Text(authorization == .authorized ? "You are all set!" :
                         authorization == .denied ? "Go to the Settings" :
                         config.primaryButtonTitle)
                        .fontWeight(.semibold)
                        .foregroundStyle(backgroundColor)   // text color
                        .padding(.horizontal, 16)
                        .padding(.vertical, 10)
                        .background(.ultraThinMaterial, in: Capsule()) // same look as secondary
                        .accessibilityLabel(authorization == .authorized ? "Continue" :
                                           authorization == .denied ? "Open Settings" :
                                           "Enable Notifications")
                }

                    .geometryGroup()
                    
                    // Secondary button (only when undecided)
                    if authorization == .notDetermined {
                        Button {
                            onSecondaryButtonTap()
                        } label: {
                            Text(config.secondaryButtonTitle)
                                .fontWeight(.semibold)
                                .foregroundStyle(backgroundColor)
                                .padding(.horizontal, 16)
                                .padding(.vertical, 10)
                                .background(.ultraThinMaterial, in: Capsule())
                        }
                    }
                }
                .padding(.horizontal, 15)
                .padding(.bottom, 20)
            }
        }
        .onDisappear { loopContinues = false }
        .task {
            let settings = await UNUserNotificationCenter.current().notificationSettings()
            authorization = settings.authorizationStatus
            onPermissionChange(authorization == .authorized)
            if authorization == .denied { onPermissionChange(false) }
        }
    }

    // MARK: - Background Layer
    @ViewBuilder
    private var backgroundLayer: some View {
        ZStack {
            if let bg = config.backgroundAssetName, !bg.isEmpty {
                Image(bg)
                    .resizable()
                    .scaledToFill()
            } else {
                Rectangle().fill(backgroundColor)
            }

            if let overlay = config.overlayAssetName, !overlay.isEmpty {
                Image(overlay)
                    .resizable()
                    .scaledToFit()
                    .opacity(0.25)
                    .padding(24)
            }
        }
    }

    // MARK: - Phone preview + animated notification
    @ViewBuilder
    private func iPhonePreview() -> some View {
        GeometryReader {
            let size = $0.size
            let scale = min(size.height / 340, 1)
            let width: CGFloat = 320
            let cornerRadius: CGFloat = 30
            ZStack(alignment: .top) {
                RoundedRectangle(cornerRadius: cornerRadius)
                    .fill(backgroundColor.opacity(0.06))
                
                RoundedRectangle(cornerRadius: cornerRadius)
                    .stroke(.gray.opacity(0.5), lineWidth: 1.5)
                    
                // Widgets & apps placeholders
                VStack(spacing: 15) {
                    HStack(spacing: 15) {
                        RoundedRectangle(cornerRadius: 20)
                        RoundedRectangle(cornerRadius: 20)
                    }
                    .frame(height: 130)
                    
                    LazyVGrid(columns: Array(repeating: GridItem(spacing: 15), count: 4), spacing: 15) {
                        ForEach(1...12, id: \.self) { _ in
                            RoundedRectangle(cornerRadius: 10)
                                .frame(height: 55)
                        }
                    }
                }
                .padding(20)
                .padding(.top, 20)
                .foregroundStyle(backgroundColor.opacity(0.1))
                
                // Status Bar
                HStack(spacing: 4) {
                    Text("9:41").fontWeight(.bold)
                    Spacer()
                    Image(systemName: "cellularbars")
                    Image(systemName: "wifi")
                    Image(systemName: "battery.50percent")
                }
                .font(.caption2)
                .padding(.horizontal, 20)
                .padding(.top, 15)
                
                NotificationView()
            }
            .frame(width: width)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            .mask {
                LinearGradient(stops: [
                    .init(color: .white, location: 0),
                    .init(color: .clear, location: 0.9)
                ], startPoint: .top, endPoint: .bottom)
                .padding(-1)
            }
            .scaleEffect(scale, anchor: .top)
        }
    }
    
    @ViewBuilder
    private func NotificationView() -> some View {
        HStack(alignment: .center, spacing: 8) {
            notificationLogo
            
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(config.notificationTitle)
                        .font(.callout)
                        .fontWeight(.medium)
                        .lineLimit(1)
                    
                    Spacer(minLength: 0)
                    
                    Text("now")
                        .font(.caption2)
                        .fontWeight(.medium)
                        .foregroundStyle(.gray)
                }
                
                Text(config.notificationContent)
                    .font(.caption2)
                    .foregroundStyle(.gray)
                    .fontWeight(.medium)
            }
        }
        .padding(12)
        .background(.background)
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .shadow(color: .gray.opacity(0.5), radius: 1.5)
        .padding(.horizontal, 12)
        .padding(.top, 40 )
        .offset(y: animateNotification ? 0 : -200)
        .clipped()
        .task { await loopAnimation() }
    }
    
    private func loopAnimation() async {
        while loopContinues {
            try? await Task.sleep(for: .seconds(0.5))
            guard loopContinues else { break }
            
            withAnimation(.smooth(duration: 1)) { animateNotification = true }
            try? await Task.sleep(for: .seconds(4))
            guard loopContinues else { break }
            
            withAnimation(.smooth(duration: 1)) { animateNotification = false }
            try? await Task.sleep(for: .seconds(1.3))
        }
    }
     
    private func askNotificationPermission() {
        Task { @MainActor in
            // Dim only the background while the system sheet animates
            withAnimation(.easeInOut(duration: 0.25)) { dimBackground = true }
            defer { withAnimation(.easeInOut(duration: 0.25)) { dimBackground = false } }
            
            do {
                let granted = try await UNUserNotificationCenter.current()
                    .requestAuthorization(options: [.alert, .badge, .sound])
                let newStatus = await UNUserNotificationCenter.current().notificationSettings().authorizationStatus
                authorization = newStatus
                onPermissionChange(granted)
            } catch {
                print("Error requesting notification permission: \(error.localizedDescription)")
                authorization = .denied
                onPermissionChange(false)
            }
        }
    }
    
    var backgroundColor: Color {
        colorScheme == .dark ? .white : .black
    }
    
    var foregroundColor: Color {
        colorScheme != .dark ? .white : .black
    }
}

#Preview {
    let config = NotificationOnboardingConfig(
        title: "Stay Connected with\nPush Notification",
        content: "Push notifications are sent to keep the users updated on the events",
        notificationTitle: "Hello User",
        notificationContent: "There is a new event near you would you like to take a look at it",
        primaryButtonTitle: "Continue",
        secondaryButtonTitle: "Ask me Later"
    )
    
    NotificationOnboarding(config: config) {
        Image(systemName: "bell.fill")
            .font(.title2)
            .foregroundStyle(.white)
            .frame(width: 40, height: 40)
            .background(.blue)
            .clipShape(RoundedRectangle(cornerRadius: 12))
    } onPermissionChange: { isApproved in
        print("Permission:", isApproved)
    } onPrimaryButtonTap: {
        print("Primary button tapped")
    } onSecondaryButtonTap: {
        print("Secondary button tapped")
    }
    .padding()
}
