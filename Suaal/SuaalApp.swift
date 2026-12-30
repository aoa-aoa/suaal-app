import SwiftUI

@main
struct SuaalApp: App {
    @State private var store = Store()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(store)
                .tint(Palette.green)
                .dynamicTypeSize(.xSmall ... .accessibility3)
        }
    }
}

struct RootView: View {
    @Environment(Store.self) private var store

    var body: some View {
        ZStack {
            if !store.data.onboarded {
                OnboardingView().transition(.opacity)
            } else if !store.data.sawOffer {
                PaywallView { store.data.sawOffer = true }.transition(.opacity)
            } else {
                MainTabs().transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.5), value: store.data.onboarded)
        .animation(.easeInOut(duration: 0.5), value: store.data.sawOffer)
    }
}

struct MainTabs: View {
    @Environment(Store.self) private var store

    var body: some View {
        @Bindable var store = store
        TabView(selection: $store.tab) {
            HomeView()
                .tabItem {
                    Label { Text("Home") } icon: { Image(uiImage: store.tab == .home ? Self.window(filled: true) : Self.window(filled: false)) }
                }
                .tag(AppTab.home)
            StoriesView()
                .tabItem { Label("Stories", systemImage: "books.vertical") }
                .tag(AppTab.stories)
            TogetherView()
                .tabItem { Label("Together", systemImage: "person.2") }
                .tag(AppTab.together)
        }
        .tint(store.tab == .stories ? Palette.ink : Lamp.glow)
        .preferredColorScheme(store.tab == .stories ? .light : .dark)
    }

    /// The little window, drawn as a tab icon.
    private static func window(filled: Bool) -> UIImage {
        let size = CGSize(width: 24, height: 26)
        return UIGraphicsImageRenderer(size: size).image { context in
            let path = UIBezierPath(cgPath: MiniWindow().path(in: CGRect(x: 3, y: 2, width: 18, height: 22)).cgPath)
            path.lineWidth = 2
            path.lineJoinStyle = .round
            path.stroke()
            if filled { path.fill() }
        }
        .withRenderingMode(.alwaysTemplate)
    }
}
