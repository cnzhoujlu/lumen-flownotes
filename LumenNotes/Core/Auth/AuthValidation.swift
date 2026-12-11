import Foundation

enum AuthValidation {
    static func isValidPhone(_ phone: String) -> Bool {
        phone.count == 11 && phone.hasPrefix("1") && phone.allSatisfy(\.isNumber)
    }
}
