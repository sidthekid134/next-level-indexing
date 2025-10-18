import Foundation
import SwiftData
import SwiftUI

@Model
final class ChocolateSection {
    @Attribute(.unique) var id: UUID
    var name: String
    var descriptionEN: String?
    @Relationship(deleteRule: .cascade, inverse: \ChocolateItem.section) var items: [ChocolateItem]

    init(id: UUID = UUID(), name: String, descriptionEN: String?, items: [ChocolateItem] = []) {
        self.id = id
        self.name = name
        self.descriptionEN = descriptionEN
        self.items = items
    }
}

enum Rating: Int, Codable, CaseIterable, Identifiable {
    case notLiked = 0
    case checkMinus = 1
    case check = 2
    case checkPlus = 3

    var id: Int { rawValue }

    var symbolName: String {
        switch self {
        case .notLiked: return "xmark.circle.fill"
        case .checkMinus: return "checkmark.circle"
        case .check: return "checkmark.circle.fill"
        case .checkPlus: return "checkmark.seal.fill"
        }
    }

    var color: Color {
        switch self {
        case .notLiked: return .red
        case .checkMinus: return .green
        case .check: return .blue
        case .checkPlus: return Color(red: 0.85, green: 0.65, blue: 0.10) // Burnt Gold
        }
    }

    var label: String {
        switch self {
        case .notLiked: return "Not liked"
        case .checkMinus: return "Check −"
        case .check: return "Check"
        case .checkPlus: return "Check +"
        }
    }
}

@Model
final class ChocolateItem {
    @Attribute(.unique) var id: UUID
    var name: String
    var descriptionEN: String?
    var imageURL: String?
    var allergies: [String]

    var eaten: Bool
    var mandatory: Bool
    var ratingRaw: Int?

    @Relationship var section: ChocolateSection?

    init(id: UUID = UUID(), name: String, descriptionEN: String?, imageURL: String?, allergies: [String] = [], eaten: Bool = false, mandatory: Bool = false, rating: Rating? = nil) {
        self.id = id
        self.name = name
        self.descriptionEN = descriptionEN
        self.imageURL = imageURL
        self.allergies = allergies
        self.eaten = eaten
        self.mandatory = mandatory
        self.ratingRaw = rating?.rawValue
    }

    var rating: Rating? {
        get { ratingRaw.flatMap { Rating(rawValue: $0) } }
        set { ratingRaw = newValue?.rawValue }
    }
}
