//
//  SwiftUIView.swift
//  Example
//
//  Created by Yahia  El-Dow on 10/11/2025.
//

import SwiftUI
import AlmatarSDK
struct SwiftUIView: View, AlmatarSDKProtocol {
    @State private var showHotel = false
    @State private var showTrips = false

    func didDismissView() {
        showHotel = false
        showTrips = false
    }

    var body: some View {
        VStack(spacing: 20) {
            Text("Main Screen")
                .font(.title)

            Button("Open Hotel") {
                showHotel = true
            }

            Button("Open Trips") {
                showTrips = true
            }
        }
        .fullScreenCover(isPresented: $showHotel) {
            HotelUIKitWrapper(delegate: self, openHotel: true)
                .ignoresSafeArea()
        }
        .fullScreenCover(isPresented: $showTrips) {
            TripsUIKitWrapper(delegate: self, openHotel: true)
                .ignoresSafeArea()
        }
    }

    func getToken(completion: @escaping (Result<String?, AlmatarSDK.AlmatarError>) -> Void) {}

    func startPayment(bookingId: String, amountInSar: Float, productType: String, completion: @escaping (Result<AlmatarPaymentStatus, AlmatarSDK.AlmatarError>) -> Void) {}
}

#Preview {
    SwiftUIView()
}

struct HotelUIKitWrapper: UIViewControllerRepresentable {
    var delegate: AlmatarSDKProtocol
    var openHotel: Bool
    
    
    func makeUIViewController(context: Context) -> UIViewController {
        if openHotel {
            return AlmatarSDK.shared.getHotelVC(delegate: delegate, language: .english) ?? UIViewController()
        } else {
            return AlmatarSDK.shared.getTripsVC(delegate: delegate, language: .english) ?? UIViewController()
        }
    }
    
    func updateUIViewController(_ uiViewController: UIViewController, context: Context) {}
}

struct TripsUIKitWrapper: UIViewControllerRepresentable {
    var delegate: AlmatarSDKProtocol
    var openHotel: Bool
    
    
    func makeUIViewController(context: Context) -> UIViewController {
        if openHotel {
            return AlmatarSDK.shared.getTripsVC(delegate: delegate, language: .english) ?? UIViewController()
        } else {
            return AlmatarSDK.shared.getTripsVC(delegate: delegate, language: .english) ?? UIViewController()
        }
    }
    
    func updateUIViewController(_ uiViewController: UIViewController, context: Context) {}
}
