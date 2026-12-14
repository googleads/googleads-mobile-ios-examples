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

import Foundation
import GoogleMobileAds
import GoogleMobileAds_Private
import UIKit

/// Demonstrates squeezeback ads.
@MainActor
class SqueezebackViewController: UIViewController, SqueezebackAdManagerDelegate {

  @IBOutlet weak var fallbackBackgroundColorValueLabel: UILabel!
  @IBOutlet weak var loadAdButton: UIButton!
  @IBOutlet weak var showAdButton: UIButton!
  @IBOutlet weak var hideAdButton: UIButton!
  @IBOutlet weak var statusLabel: UILabel!

  private let fallbackBackgroundColors: [(title: String, color: UIColor?)] = [
    ("Default", nil),
    ("Dark Gray", .darkGray),
    ("Black", .black),
    ("Blue", .blue),
    ("Red", .red),
  ]

  private var selectedFallbackBackgroundColor: UIColor?

  override func viewDidLoad() {
    super.viewDidLoad()

    let manager = SqueezebackAdManager.shared
    manager.delegate = self
    updateButtonStates()

    if manager.isAdShowing {
      statusLabel.text = "Squeezeback ad shown."
    } else if manager.isAdAvailable {
      statusLabel.text = "Squeezeback ad loaded."
    }
  }

  // MARK: - Actions

  @IBAction func fallbackBackgroundColorRowTapped(_ sender: UIButton) {
    let sheet = UIAlertController(
      title: "Fallback Background Color",
      message: "Select a fallback background color for the squeezeback ad.",
      preferredStyle: .actionSheet
    )

    for item in fallbackBackgroundColors {
      sheet.addAction(
        UIAlertAction(title: item.title, style: .default) { [weak self] _ in
          guard let self else { return }
          self.selectedFallbackBackgroundColor = item.color
          self.fallbackBackgroundColorValueLabel.text = item.title
        }
      )
    }

    sheet.addAction(UIAlertAction(title: "Cancel", style: .cancel))

    if let popover = sheet.popoverPresentationController {
      popover.sourceView = sender
      popover.sourceRect = sender.bounds
    }

    present(sheet, animated: true)
  }

  @IBAction func loadAdButtonTapped(_ sender: Any) {
    guard !SqueezebackAdManager.shared.isAdShowing else { return }

    loadAdButton.isEnabled = false
    showAdButton.isEnabled = false
    hideAdButton.isEnabled = false
    statusLabel.text = "Loading squeezeback ad..."

    Task {
      do {
        try await SqueezebackAdManager.shared.loadAd()
        if SqueezebackAdManager.shared.isAdAvailable {
          statusLabel.text = "Squeezeback ad loaded."
        }
      } catch {
        print("Squeezeback ad failed to load: \(error.localizedDescription)")
        statusLabel.text = "Squeezeback ad failed to load: \(error.localizedDescription)"
      }
      updateButtonStates()
    }
  }

  @IBAction func showAdButtonTapped(_ sender: Any) {
    guard SqueezebackAdManager.shared.isAdAvailable else { return }

    showAdButton.isEnabled = false
    let options = SqueezebackAdOptions()
    options.fallbackBackgroundColor = selectedFallbackBackgroundColor
    SqueezebackAdManager.shared.showAd(options: options)
  }

  @IBAction func hideAdButtonTapped(_ sender: Any) {
    SqueezebackAdManager.shared.hideAd()
  }

  private func updateButtonStates() {
    let manager = SqueezebackAdManager.shared
    loadAdButton.isEnabled = !manager.isAdShowing
    showAdButton.isEnabled = manager.isAdAvailable
    hideAdButton.isEnabled = manager.isAdShowing
  }

  // MARK: - SqueezebackAdManagerDelegate

  func squeezebackAdManagerDidShowAd(_ manager: SqueezebackAdManager) {
    statusLabel.text = "Squeezeback ad shown."
    updateButtonStates()
  }

  func squeezebackAdManagerDidHideAd(_ manager: SqueezebackAdManager) {
    statusLabel.text = "Squeezeback ad hidden."
    updateButtonStates()
  }

  func squeezebackAdManager(
    _ manager: SqueezebackAdManager, didFailToShowAdWith error: Error
  ) {
    statusLabel.text = "Squeezeback ad failed to show: \(error.localizedDescription)"
    updateButtonStates()
  }
}
