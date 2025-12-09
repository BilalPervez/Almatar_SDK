//
//  ViewController.swift
//  Example
//
//  Created by Yahia  El-Dow on 21/09/2025.
//

import UIKit
import AlmatarSDK

class ViewController: UIViewController {

    var confirmationKey = "pMKPobZEr9"
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.addGradientBackgroundImage()
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
    }
    
    @IBAction func openHotel(_ sender: Any) {
        AlmatarSDK.shared.navigateToHotel(from: self.getNavigation(),
                                          delegate: self,
                                          language: getLanguage())
    }
    
    @IBAction func openFlight(_ sender: Any) {
        AlmatarSDK.shared.navigateToFlight(from: self.getNavigation(),
                                           delegate: self,
                                           language: getLanguage())
    }
    
    @IBAction func openTrips(_ sender: Any) {
        AlmatarSDK.shared.navigateToTrips(from: self.getNavigation(),
                                          delegate: self,
                                          language: getLanguage())
    }
    
    @IBAction func openFlightConfrimation(_ sender: Any) {
        AlmatarSDK.shared.navigateToFlightConfirmation(from: self.getNavigation(),
                                                       delegate: self,
                                                       language: getLanguage(),
                                                       bookingKey: "200184069")
    }

    @IBAction func openHotelConfrimation(_ sender: Any) {
        AlmatarSDK.shared.navigateToHotelConfirmation(from: self.getNavigation(),
                                                      delegate: self,
                                                      language: getLanguage(),
                                                      bookingKey: "JVk1y1L4k1")
    }
    
    private func getNavigation() -> UINavigationController {
        guard let nav = self.navigationController else {
            return UINavigationController()
        }
        return nav
    }
    
    @IBAction func changeLanguageButtonAction(_ sender: Any) {
        Bundle.main.language = Bundle.main.language == "ar" ? "en" : "ar"
        print("Current language code: \(Bundle.main.language ?? "no langage")") // e.g., "en" for English, "fr" for French
    }
    
    func getLanguage() -> AlmatarSDK.AlmatarLanguage {
        return Bundle.main.language == "ar" ? .arabic : .english
    }
    
    func getRootVC() -> UIViewController {
        UIApplication.firstKeyWindow?.rootViewController ?? self
    }
    
    func showPopup(_ message: String) {
        getRootVC().showAlert(title: "error", message: message)
    }
}

extension ViewController: AlmatarSDKProtocol {
    func didDismissView() {
        dLog("Dimiss")
    }
    
    func getToken(completion: @escaping (Result<String?, AlmatarSDK.AlmatarError>) -> Void) {
        generateToken { result in
            switch result {
            case .success(let token):
                print("Access Token: \(token)")
                completion(.success(token))
            case .failure(let error):
                print("Error: \(error.localizedDescription)")
            }
        }

     
    }

    func startPayment(
        bookingId: String,
        amountInSar: Float,
        productType: String,
        completion: @escaping (Result<AlmatarPaymentStatus, AlmatarSDK.AlmatarError>) -> Void
    ) {
        completion(.success(.success))
    }
    
    func didCompleteFromAlmatarPayment(bookingId: String, confirmationKey: String, module: AlmatarModule) {
        dLog("Did complete Hotel flow with booking Id \(bookingId)")
        dLog("Did complete Hotel flow with confirmation Key\(confirmationKey)")
        dLog("Did complete Hotel flow with module \(module)")
        
        
    }
}

private var bundleKey: UInt8 = 0

extension Bundle {
    var language: String? {
        get {
            return objc_getAssociatedObject(self, &bundleKey) as? String
        }
        set {
            objc_setAssociatedObject(self, &bundleKey, newValue, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
            object_setClass(self, newValue == nil ? Bundle.self : LocalizedBundle.self)
        }
    }
}

private class LocalizedBundle: Bundle {
    override func localizedString(forKey key: String, value: String?, table tableName: String?) -> String {
        guard let language = Bundle.main.language,
              let path = Bundle.main.path(forResource: language, ofType: "lproj"),
              let bundle = Bundle(path: path) else {
            return super.localizedString(forKey: key, value: value, table: tableName)
        }
        return bundle.localizedString(forKey: key, value: value, table: tableName)
    }
}

extension UIApplication {
    static var firstKeyWindow: UIWindow? {
        // 1
        let windowScenes = UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
        // 2
        let activeScene = windowScenes
            .filter { $0.activationState == .foregroundActive }
        // 3
        let firstActiveScene = activeScene.first
        // 4
        let keyWindow = firstActiveScene?.keyWindow
        
        return keyWindow
    }
}

extension UIViewController {
    
    func showAlert(title: String?, message: String) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        let yesAction = UIAlertAction(title: "ok", style: .default) { _ in
        }
        alert.addAction(yesAction)
        let messageText = NSMutableAttributedString(
            string: message,
            attributes: [
                NSAttributedString.Key.foregroundColor: UIColor.darkGray,
                NSAttributedString.Key.font: UIFont.systemFont(ofSize: 12)
            ]
        )
        alert.setValue(messageText, forKey: "attributedMessage")
        present(alert, animated: true, completion: nil)
    }
}

extension String {
    func getAsDate(_ format: String = "MMM dd yyyy hh:mma", inGMT: Bool = false ) -> Date? {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = format
        if inGMT {
            dateFormatter.timeZone = TimeZone(identifier: "GMT")
        }
        dateFormatter.locale = Locale(identifier: "en_US")
        let date = dateFormatter.date(from: self)
        return  date
    }

}

