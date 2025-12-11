import Foundation
import SwiftUI

// Extension untuk mengubah String "Rp 10.000" menjadi Double 10000.0
extension String {
    var cleanAmount: Double {
        let cleaner = self.replacingOccurrences(of: "Rp", with: "")
                          .replacingOccurrences(of: ".", with: "")
                          .replacingOccurrences(of: " ", with: "")
                          .trimmingCharacters(in: .whitespacesAndNewlines)
        return Double(cleaner) ?? 0.0
    }
}

// Extension untuk mengubah Double menjadi String "Rp ..."
extension Double {
    var toRupiah: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.locale = Locale(identifier: "id_ID")
        formatter.currencySymbol = "Rp "
        formatter.maximumFractionDigits = 0
        return formatter.string(from: NSNumber(value: self)) ?? "Rp 0"
    }
}
