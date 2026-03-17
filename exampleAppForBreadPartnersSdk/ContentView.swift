import SwiftUI
import WebKit
import BreadPartnersSDKSwift
import Foundation

struct ContentView: View {
    @State var textVal: String = "Loading Brand Placement."
    @State private var showingDetailView = false
    @State private var shouldCallRTPS = false
    @State private var shouldOpenExperience = false
    
    var body: some View {
        VStack(spacing: 16) {
            MyViewControllerWrapper(shouldOpenExperience: $shouldOpenExperience, shouldCallRTPS: $shouldCallRTPS)
            Button("Open Experience") {
                shouldOpenExperience = true
            }
            Button("RTPS") {
                shouldCallRTPS = true
            }
        }
    }
}

class MyCustomViewController: UIViewController {
    
    override func viewDidAppear(_ animated: Bool) {
            super.viewDidAppear(animated)
            Task {
                await BreadPartnersSDK.shared.setup(
                    environment: BreadPartnersEnvironment.stage,
                    integrationKey: Configuration.integrationKey,
                    enableLog: true
                )
                generatePlacement()
            }
        }
    
    func generatePlacement() {
        let style = Configuration.theme["blue"]!
        let blackColor = "#000000"
        
        Task {
            await BreadPartnersSDK.shared.registerPlacements(
                merchantConfiguration: Configuration.merchantConfiguration,
                placementsConfiguration: Configuration.placementsConfiguration,
                splitTextAndAction: false,
                forSwiftUI: false
            ) {
                event in
                switch event {
                case .renderTextViewWithLink(let textView):

                    textView.font = UIFont(
                        name: style.fontFamily, size: Double(style.xlargeTextSize))
                    textView.textColor = UIColor.black
                    textView.linkTextAttributes = [
                        .foregroundColor: UIColor(hex: style.primaryColor)
                    ]

                    self.view.addSubview(textView)

                    textView.translatesAutoresizingMaskIntoConstraints = false

                    NSLayoutConstraint.activate([
                        textView.centerXAnchor.constraint(
                            equalTo: self.view.centerXAnchor),
                        textView.topAnchor.constraint(
                            equalTo: self.view.topAnchor, constant: 100),
                        textView.leadingAnchor.constraint(
                            equalTo: self.view.leadingAnchor, constant: 20),
                        textView.trailingAnchor.constraint(
                            equalTo: self.view.trailingAnchor, constant: -20),
                    ])

                case .renderSeparateTextAndButton(let textView, let button):

                    textView.font = UIFont(
                        name: style.fontFamily, size: Double(style.mediumTextSize))
                    textView.textColor = UIColor(hex: blackColor)

                    button.setTitleColor(UIColor.white, for: .normal)
                    button.titleLabel?.font = UIFont(
                        name: style.fontFamily, size: Double(style.mediumTextSize))
                    button.backgroundColor =
                    UIColor(hex: style.primaryColor)
                    button.layer.cornerRadius = 25.0

                    DispatchQueue.main.async {

                        self.view.addSubview(textView)
                        self.view.addSubview(button)
                        textView.translatesAutoresizingMaskIntoConstraints =
                            false
                        button.translatesAutoresizingMaskIntoConstraints = false

                        NSLayoutConstraint.activate([
                            textView.centerXAnchor.constraint(
                                equalTo: self.view.centerXAnchor),
                            textView.topAnchor.constraint(
                                equalTo: self.view.topAnchor, constant: 100),
                            textView.leadingAnchor.constraint(
                                equalTo: self.view.leadingAnchor, constant: 20),
                            textView.trailingAnchor.constraint(
                                equalTo: self.view.trailingAnchor, constant: -20
                            ),

                            button.widthAnchor.constraint(equalToConstant: 150),
                            button.trailingAnchor.constraint(
                                equalTo: self.view.trailingAnchor, constant: -20
                            ),
                            button.heightAnchor.constraint(equalToConstant: 50),
                            button.topAnchor.constraint(
                                equalTo: textView.bottomAnchor, constant: 20),
                        ])
                    }
                case .onSDKEventLog(_):
                    print("")
                case .renderPopupView(let view):
                    DispatchQueue.main.async {
                        self.present(view, animated: true)
                    }
                case .cardApplicationStatus(let status):
                    print("BreadPartnerSDK::Card application status: \(status)")
                case .actionButtonTapped:
                    print("BreadPartnerSDK::Popup action button was tapped!")
                case .screenName(let name):
                    print("BreadPartnerSDK::Screen name: \(name)")
                case .webViewSuccess(let result):
                    print("BreadPartnerSDK::WebView success with result: \(result)")
                case .webViewFailure(let error):
                    print("BreadPartnerSDK::WebView interaction failed with error: \(error)")
                case .popupClosed:
                    print("BreadPartnerSDK::Popup closed!")
                case .sdkError(let error):
                    print("BreadPartnerSDK::SDK encountered an error: \(error)")
                default:
                    break
                }

            }
        }
    }
    
    func openExperienceFlow() {
        Task {
            await BreadPartnersSDK.shared.openExperienceForPlacement(
                merchantConfiguration: Configuration.merchantConfiguration,
                placementsConfiguration: Configuration.placementsConfiguration,
                forSwiftUI: false
            ) {
                event in
                switch event {
                case .renderPopupView(let view):
                    DispatchQueue.main.async {
                        self.present(view, animated: true)
                    }
                case .webViewSuccess(let result):
                    print("BreadPartnerSDK::WebView success with result: \(result)")
                case .webViewFailure(let error):
                    print("BreadPartnerSDK::WebView interaction failed with error: \(error)")
                case .sdkError(let error):
                    print("BreadPartnerSDK::SDK encountered an error: \(error)")
                case .onSDKEventLog(_):
                    print("")
                default:
                    break
                }

            }
        }
    }
    
    func rtpsCall() {
        let rtpsData = RTPSData(
            order: Order(
                totalPrice: CurrencyValue(
                    currency: "USD",
                    value: 50000)
            ), locationType: BreadPartnersLocationType.checkout,
            prescreenId: 12,
            mockResponse: BreadPartnersMockOptions.success
        )

        let placementsConfiguration = PlacementConfiguration(
            rtpsData: rtpsData
        )

        let merchantConfiguration = MerchantConfiguration(
            buyer: BreadPartnersBuyer(
                givenName: "MARK",
                familyName: "BRYANT",
                birthDate: "02/21/1963",
                billingAddress: BreadPartnersAddress(
                    address1: "99 WARD DR",
                    locality: "STEUBENVILLE",
                    region: "OH",
                    postalCode: "43953")
            ),
            storeNumber: "8883",
            env: BreadPartnersEnvironment.stage
        )

        Task {
            await BreadPartnersSDK.shared.silentRTPSRequest(
                merchantConfiguration: merchantConfiguration,
                placementsConfiguration: placementsConfiguration,
            ) {
                event in
                switch event {
                case .renderPopupView(let view):
                    self.present(view, animated: true)
                    print("BreadPartnerSDK::Successfully rendered PopupView.")
                case .webViewSuccess(let result):
                    print("BreadPartnerSDK::WebView success with result: \(result)")
                case .onSDKEventLog(let logs) :
                    print("BreadPartnerSDK::Log: \(logs)")
                case .sdkError(let error):
                    print("BreadPartnerSDK::RTPS SDK Error - \(error.localizedDescription)")
                default:
                    break
                }
            }
        }
    }
}

struct MyViewControllerWrapper: UIViewControllerRepresentable {
    typealias UIViewControllerType = MyCustomViewController
    
    var shouldOpenExperience: Binding<Bool>? = nil
    var shouldCallRTPS: Binding<Bool>? = nil
    
    func makeUIViewController(context: Context) -> MyCustomViewController {
        return MyCustomViewController()
    }
    
    func updateUIViewController(_ uiViewController: MyCustomViewController, context: Context) {
        if let shouldOpenExperience = shouldOpenExperience, shouldOpenExperience.wrappedValue {
            uiViewController.openExperienceFlow()
            DispatchQueue.main.async {
                shouldOpenExperience.wrappedValue = false
            }
        }
        if let shouldCallRTPS = shouldCallRTPS, shouldCallRTPS.wrappedValue {
            uiViewController.rtpsCall()
            DispatchQueue.main.async {
                shouldCallRTPS.wrappedValue = false
            }
        }
    }
}

