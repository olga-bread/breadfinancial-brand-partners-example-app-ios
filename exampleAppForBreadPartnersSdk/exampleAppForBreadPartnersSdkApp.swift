import SwiftUI
import BreadPartnersSDKSwift

@main
struct exampleAppForBreadPartnersSdkAppWrapper {
    static func main() {
        if #available(iOS 14.0, *) {
            exampleAppForBreadPartnersSdkApp.main()
        }
        else {
            UIApplicationMain(CommandLine.argc, CommandLine.unsafeArgv, nil, NSStringFromClass(SceneDelegate.self))
        }
    }
}

@available(iOS 14.0, *)
struct exampleAppForBreadPartnersSdkApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}

class SceneDelegate: UIResponder, UIWindowSceneDelegate {

    var window: UIWindow?

    func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options connectionOptions: UIScene.ConnectionOptions) {
        let contentView = ContentView()

        if let windowScene = scene as? UIWindowScene {
            let window = UIWindow(windowScene: windowScene)
            window.rootViewController = UIHostingController(rootView: contentView)
            self.window = window
            window.makeKeyAndVisible()
        }
    }
}
