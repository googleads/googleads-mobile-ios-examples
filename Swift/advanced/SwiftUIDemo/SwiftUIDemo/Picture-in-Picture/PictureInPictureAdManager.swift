//
//  Copyright 2026 Google LLC
//
//  Licensed under the Apache License, Version 2.0 (the "License");
//  you may not use this file except in compliance with the License.
//  You may obtain a copy of the License at
//
//      http://www.apache.org/licenses/LICENSE-2.0
//
//  Unless required by applicable law or agreed to in writing, software
//  distributed under the License is distributed on an "AS IS" BASIS,
//  WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
//  See the License for the specific language governing permissions and
//  limitations under the License.
//

import Combine
import Foundation
import GoogleMobileAds
import GoogleMobileAds_Private

/// Singleton that loads, manages lifecycle, and handles events for Picture-in-Picture (PiP) ads.
@MainActor
final class PictureInPictureAdManager: NSObject, ObservableObject {
  /// Lifecycle events emitted by the active Picture-in-Picture ad.
  enum AdEvent {
    case shown
    case hidden
    case failedToShow(Error)
  }

  static let shared = PictureInPictureAdManager()

  @Published private(set) var pipAd: PictureInPictureAd?
  @Published private(set) var isAdShowing = false
  private(set) var isPresentingScreen = false

  private let adEventSubject = PassthroughSubject<AdEvent, Never>()
  private let adUnitID = "ca-app-pub-3940256099942544/8810945611"

  /// Publisher that emits lifecycle events for the active ad.
  var adEvents: AnyPublisher<AdEvent, Never> {
    adEventSubject.eraseToAnyPublisher()
  }

  /// A Boolean value indicating whether an ad is loaded and available to show.
  var isAdAvailable: Bool {
    pipAd != nil
  }

  private override init() {
    super.init()
  }

  /// Loads a Picture-in-Picture ad.
  func loadAd() async throws {
    let ad = try await PictureInPictureAd.load(
      with: adUnitID,
      request: Request()
    )
    print("Picture-in-Picture ad loaded.")

    pipAd?.hide()
    ad.delegate = self
    pipAd = ad
    isAdShowing = false
    isPresentingScreen = false
  }

  /// Shows the Picture-in-Picture ad with the provided options.
  func showAd(options: PictureInPictureAdOptions) {
    guard let ad = pipAd else {
      print("No Picture-in-Picture ad available to show.")
      return
    }
    ad.show(with: options)
  }

  /// Hides the currently showing Picture-in-Picture ad.
  func hideAd() {
    pipAd?.hide()
  }

  /// Destroys the Picture-in-Picture ad and cleans up resources.
  func destroyAd() {
    pipAd?.hide()
    pipAd = nil
    isAdShowing = false
    isPresentingScreen = false
  }
}

// MARK: - PictureInPictureAdDelegate

extension PictureInPictureAdManager: PictureInPictureAdDelegate {
  func pictureInPictureAdDidShow(_ pictureInPictureAd: PictureInPictureAd) {
    // Ignore callbacks from a previously replaced or destroyed ad.
    guard pictureInPictureAd === pipAd else { return }
    print("Picture-in-Picture ad shown.")
    isAdShowing = true
    adEventSubject.send(.shown)
  }

  func pictureInPictureAdDidHide(_ pictureInPictureAd: PictureInPictureAd) {
    // Ignore callbacks from a previously replaced or destroyed ad.
    guard pictureInPictureAd === pipAd else { return }
    print("Picture-in-Picture ad hidden.")
    isAdShowing = false
    adEventSubject.send(.hidden)
  }

  func pictureInPictureAdDidFailToShow(
    _ pictureInPictureAd: PictureInPictureAd, error: Error
  ) {
    // Ignore callbacks from a previously replaced or destroyed ad.
    guard pictureInPictureAd === pipAd else { return }
    print("Picture-in-Picture ad failed to show: \(error.localizedDescription)")
    isAdShowing = false
    adEventSubject.send(.failedToShow(error))
  }

  func pictureInPictureAdDidRecordImpression(_ pictureInPictureAd: PictureInPictureAd) {
    print("Picture-in-Picture ad recorded an impression.")
  }

  func pictureInPictureAdDidRecordClick(_ pictureInPictureAd: PictureInPictureAd) {
    print("Picture-in-Picture ad recorded a click.")
  }

  func pictureInPictureAd(
    _ pictureInPictureAd: PictureInPictureAd, didRecordPaidEventWith value: AdValue
  ) {
    print("Picture-in-Picture ad paid: \(value.value) \(value.currencyCode)")
  }

  func pictureInPictureAdWillPresentScreen(_ pictureInPictureAd: PictureInPictureAd) {
    // Ignore callbacks from a previously replaced or destroyed ad.
    guard pictureInPictureAd === pipAd else { return }
    print("Picture-in-Picture ad will present screen.")
    isPresentingScreen = true
  }

  func pictureInPictureAdWillDismissScreen(_ pictureInPictureAd: PictureInPictureAd) {
    print("Picture-in-Picture ad will dismiss screen.")
  }

  func pictureInPictureAdDidDismissScreen(_ pictureInPictureAd: PictureInPictureAd) {
    // Ignore callbacks from a previously replaced or destroyed ad.
    guard pictureInPictureAd === pipAd else { return }
    print("Picture-in-Picture ad dismissed screen.")
    isPresentingScreen = false
  }
}
