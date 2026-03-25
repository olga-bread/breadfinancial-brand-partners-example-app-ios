import SwiftUI
import WebKit
import BreadPartnersSDKSwift
import Foundation

struct ContentView: View {
    @State var textVal: String = "Loading Brand Placement."
    @State private var showingDetailView = false
    @State private var shouldCallRTPS = false
    @State private var shouldOpenExperience = false
    @State private var swiftUITextView: AnyView? = nil
    
    var body: some View {
        VStack(spacing: 16) {
            // Display the SwiftUI text view if available
            if let textView = swiftUITextView {
                textView
            }
            
            MyViewControllerWrapper(
                swiftUITextView: $swiftUITextView,
                shouldOpenExperience: $shouldOpenExperience,
                shouldCallRTPS: $shouldCallRTPS
            )
            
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
    
    var onSwiftUITextViewReceived: ((AnyView) -> Void)?
    
    override func viewDidAppear(_ animated: Bool) {
            super.viewDidAppear(animated)
            Task {
                await BreadPartnersSDK.shared.setup(
                    environment: BreadPartnersEnvironment.prod,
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
                if case .onSDKEventLog = event {
                    // Skip printing for onSDKEventLog events
                } else {
                    print("BreadPartnerSDK::Event type: \(event)")
                }
                switch event {
                case .renderTextViewWithLink(let textView):
                    // Apply font size to the attributed text while preserving HTML formatting
                    if let attributedText = textView.attributedText {
                        let mutableAttributedString = NSMutableAttributedString(attributedString: attributedText)
                        let fullRange = NSRange(location: 0, length: mutableAttributedString.length)
                        
                        // Set base text color to black
                        mutableAttributedString.addAttribute(.foregroundColor, value: UIColor.black, range: fullRange)
                        
                        // Update font sizes while preserving traits (bold, italic, superscript, etc.)
                        mutableAttributedString.enumerateAttributes(in: fullRange, options: []) { attributes, range, _ in
                            // Check if this is superscript by looking for baseline offset
                            let baselineOffset = attributes[.baselineOffset] as? NSNumber
                            let isSuperscript = (baselineOffset?.floatValue ?? 0) > 0
                            
                            if let currentFont = attributes[.font] as? UIFont {
                                // Use smaller size for superscript, regular size for normal text
                                let newSize = isSuperscript ? CGFloat(style.smallTextSize) : CGFloat(style.mediumTextSize)

                                // Preserve font traits (bold, italic)
                                let fontDescriptor = currentFont.fontDescriptor
                                let newFontDescriptor = fontDescriptor.withSize(newSize)
                                let newFont = UIFont(descriptor: newFontDescriptor, size: newSize)
                                
                                mutableAttributedString.addAttribute(.font, value: newFont, range: range)
                            } else {
                                // If no font attribute, add default font
                                let defaultSize = isSuperscript ? CGFloat(style.smallTextSize) : CGFloat(style.mediumTextSize)
                                let defaultFont = UIFont.systemFont(ofSize: defaultSize)
                                mutableAttributedString.addAttribute(.font, value: defaultFont, range: range)
                            }
                        }
                        
                        textView.attributedText = mutableAttributedString
                    }
                    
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
                
                case .renderSwiftUITextViewWithLink(let swiftUITextView):
                    // SwiftUI text view with HTML formatting preserved
                    print("BreadPartnerSDK::Received SwiftUI text view with formatted HTML content")
                    
                    // The SDK provides a view with attributed string that has default font sizes
                    // We need to extract and modify the attributed string to apply custom sizes
                    // Since we can't modify the view directly, we'll wrap it with proper styling
                    
                    let styledView = swiftUITextView
                        .linkColor(Color(hex: style.primaryColor))
                        .foregroundColor(.black)
                    
                    // Pass the styled view to SwiftUI for display
                    DispatchQueue.main.async {
                        self.onSwiftUITextViewReceived?(AnyView(styledView))
                    }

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
                case .textClicked:
                    print("BreadPartnerSDK::Custom logic should be here")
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
                if case .onSDKEventLog = event {
                    // Skip printing for onSDKEventLog events
                } else {
                    print("BreadPartnerSDK::Event type: \(event)")
                }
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
//            order: Order(
//                totalPrice: CurrencyValue(
//                    currency: "USD",
//                    value: 50000)
//            ),
            locationType: BreadPartnersLocationType.checkout,
//            prescreenId: 813640000094,
//            customerAcceptedOffer: true,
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
                    country: "United States",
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
                if case .onSDKEventLog = event {
                    // Skip printing for onSDKEventLog events
                } else {
                    print("BreadPartnerSDK::Event type: \(event)")
                }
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
    
    @Binding var swiftUITextView: AnyView?
    var shouldOpenExperience: Binding<Bool>? = nil
    var shouldCallRTPS: Binding<Bool>? = nil
    
    func makeUIViewController(context: Context) -> MyCustomViewController {
        let vc = MyCustomViewController()
        vc.onSwiftUITextViewReceived = { textView in
            self.swiftUITextView = textView
        }
        return vc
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

// MARK: - Color Extension for Hex Support
extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }
        
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue:  Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}
