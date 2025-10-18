import Foundation
import SwiftData

struct CatalogSeed: Codable {
    struct Localized: Codable { let en: String? }
    struct Item: Codable {
        let name: String
        let description: Localized?
        let image_url: String?
        let allergies: [String]?
    }
    struct Section: Codable {
        let name: String
        let description: Localized?
        let items: [Item]
    }
    let source: String
    let sections: [Section]
}

enum SeedDataLoader {
    static func loadSeed(into context: ModelContext) throws {
        guard let url = Bundle.main.url(forResource: "chocolates", withExtension: "json") else { return }
        let data = try Data(contentsOf: url)
        let decoded = try JSONDecoder().decode(CatalogSeed.self, from: data)
        
        // Fetch all existing sections
        let sectionFetch = FetchDescriptor<ChocolateSection>(predicate: nil)
        let existingSections = try context.fetch(sectionFetch)
        
        // Create a map of existing sections by name
        var sectionMap: [String: ChocolateSection] = [:]
        for section in existingSections {
            sectionMap[section.name] = section
        }
        
        // Fetch all existing items
        let itemFetch = FetchDescriptor<ChocolateItem>(predicate: nil)
        let existingItems = try context.fetch(itemFetch)
        
        // Create a map of existing items by name (for preserving user data)
        var itemMap: [String: ChocolateItem] = [:]
        for item in existingItems {
            itemMap[item.name] = item
        }

        // Process each section from JSON
        for sectionData in decoded.sections {
            let section: ChocolateSection
            
            if let existingSection = sectionMap[sectionData.name] {
                // Update existing section
                section = existingSection
                section.descriptionEN = sectionData.description?.en
                // Clear items array to rebuild it
                section.items.removeAll()
            } else {
                // Create new section
                section = ChocolateSection(name: sectionData.name, descriptionEN: sectionData.description?.en, items: [])
                context.insert(section)
                sectionMap[sectionData.name] = section
            }
            
            // Process items in this section
            for itemData in sectionData.items {
                if let existingItem = itemMap[itemData.name] {
                    // Update existing item - preserve user data (rating, eaten, mandatory)
                    existingItem.descriptionEN = itemData.description?.en
                    existingItem.imageURL = itemData.image_url
                    existingItem.allergies = itemData.allergies ?? []
                    existingItem.section = section
                    section.items.append(existingItem)
                } else {
                    // Create new item
                    let newItem = ChocolateItem(
                        name: itemData.name,
                        descriptionEN: itemData.description?.en,
                        imageURL: itemData.image_url,
                        allergies: itemData.allergies ?? [],
                        eaten: false,
                        mandatory: false,
                        rating: nil
                    )
                    newItem.section = section
                    section.items.append(newItem)
                    context.insert(newItem)
                    itemMap[itemData.name] = newItem
                }
            }
        }
        
        try context.save()
    }
}
