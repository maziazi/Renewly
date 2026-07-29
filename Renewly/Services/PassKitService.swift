//
//  PassKitService.swift
//  Renewly
//

import PassKit
import UIKit

/// Wraps Wallet pass presentation for items nearing their deadline.
///
/// Real `.pkpass` files must be signed with an Apple Developer
/// distribution certificate — that's outside what's reachable in a
/// hackathon build (see Execution Plan §8's documented fallback). This
/// service is written against that eventual signed-pass path, but the
/// entry point used today (`canAddPasses` / `presentAddPasses`) degrades
/// honestly: it reports whether Wallet is even reachable on this device
/// rather than pretending a pass exists when it doesn't.
enum PassKitService {
    /// Whether this device can add passes to Wallet at all — false in
    /// Simulator and on devices without the Wallet app.
    static var canAddPasses: Bool {
        PKAddPassesViewController.canAddPasses()
    }

    /// Presents the standard Wallet add-pass sheet for a signed pass.
    /// Call once a `.pkpass` `Data` is available from a signing service
    /// (see the note above — not implemented in this MVP).
    static func presentAddPass(_ passData: Data, from presenter: UIViewController) {
        guard let pass = try? PKPass(data: passData),
              let controller = PKAddPassesViewController(pass: pass) else { return }
        presenter.present(controller, animated: true)
    }
}
