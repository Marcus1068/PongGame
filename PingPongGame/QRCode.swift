// QRCode.swift
//
// Turns a web address into a QR code image. Apple TV has no browser, so the
// About screen shows codes that a phone can scan instead of links.

import CoreImage
import CoreImage.CIFilterBuiltins
import Foundation

/// Creates QR code images for web addresses.
enum QRCode {
    /// A QR code for `url`, one pixel per module, or nil if Core Image can't
    /// produce one. Draw it without interpolation so the modules stay sharp.
    static func image(for url: URL) -> CGImage? {
        let filter = CIFilter.qrCodeGenerator()
        filter.message = Data(url.absoluteString.utf8)
        // Medium error correction still scans well from a TV across a room.
        filter.correctionLevel = "M"
        guard let output = filter.outputImage else { return nil }
        return CIContext().createCGImage(output, from: output.extent)
    }
}
