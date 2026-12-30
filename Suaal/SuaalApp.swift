import SwiftUI

@main
struct SuaalApp: App {
    @State private var store = Store()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(store)
                .tint(Palette.green)
                .dynamicTypeSize(.xSmall ... .accessibility1)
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
                .tabItem { Label("Home", systemImage: "house.fill") }
                .tag(AppTab.home)
            LearnView()
                .tabItem { Label("Learn", systemImage: "book.fill") }
                .tag(AppTab.learn)
            GamesView()
                .tabItem { Label("Games", systemImage: "gamecontroller.fill") }
                .tag(AppTab.games)
            TokensView()
                .tabItem { Label("Tokens", systemImage: "circle.hexagongrid.fill") }
                .tag(AppTab.tokens)
        }
        .tint(Palette.gold)
        .preferredColorScheme(.dark)     // every tab is a night scene
    }
}
