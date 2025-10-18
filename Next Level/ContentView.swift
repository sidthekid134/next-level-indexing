//
//  ContentView.swift
//  Next Level
//
//  Created by Sid Moparthi on 10/16/25.
//

import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var sections: [ChocolateSection]

    @State private var searchText: String = ""

    private struct SectionSlice: Identifiable {
        let id = UUID()
        let name: String
        let descriptionEN: String?
        let items: [ChocolateItem]
    }
    
    // Define custom section order
    private let sectionOrder: [String] = [
        "Irrésistibles",
        "Manons",
        "Caramel",
        "Cornets",
        "Pralines",
        "Ganaches (Additional List from Search)",
        "Gianduja",
        "Truffles",
        "Bonbons",
        "Carrés",
        "Pairing",
        "Duets",
        "Amusettes",
        "Marzipan",
        "Confectionery"
    ]

    private var filteredSections: [SectionSlice] {
        let sectionsToUse: [SectionSlice]
        
        if searchText.isEmpty {
            sectionsToUse = sections.map { SectionSlice(name: $0.name, descriptionEN: $0.descriptionEN, items: $0.items) }
        } else {
            let needle = searchText.lowercased()
            sectionsToUse = sections.compactMap { section in
                let filteredItems = section.items.filter { item in
                    item.name.lowercased().contains(needle) || (item.descriptionEN?.lowercased().contains(needle) ?? false)
                }
                return filteredItems.isEmpty ? nil : SectionSlice(name: section.name, descriptionEN: section.descriptionEN, items: filteredItems)
            }
        }
        
        // Sort sections by custom order
        return sectionsToUse.sorted { section1, section2 in
            let index1 = sectionOrder.firstIndex(of: section1.name) ?? Int.max
            let index2 = sectionOrder.firstIndex(of: section2.name) ?? Int.max
            return index1 < index2
        }
    }

    var body: some View {
        NavigationSplitView {
            Group {
                if sections.isEmpty {
                    ContentUnavailableView("Loading Chocolates", systemImage: "sparkles", description: Text("Loading catalog…"))
                } else {
                    ScrollView {
                        let columns = [GridItem(.adaptive(minimum: 120), spacing: 16)]
                        LazyVGrid(columns: columns, spacing: 16) {
                            ForEach(filteredSections) { section in
                                Section(header: sectionHeader(name: section.name, description: section.descriptionEN)) {
                                    ForEach(section.items) { item in
                                        NavigationLink {
                                            ChocolateDetailView(item: item)
                                        } label: {
                                            VStack(spacing: 0) {
                                                // Image area
                                                ThumbAsyncImage(url: item.imageURL.flatMap(URL.init(string:))) { image in
                                                    image
                                                        .resizable()
                                                        .scaledToFit()
                                                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                                                        .padding(16)
                                                } placeholder: {
                                                    ZStack {
                                                        Color.white
                                                        ProgressView()
                                                    }
                                                }
                                                .frame(height: 120)
                                                .frame(maxWidth: .infinity)

                                                // Title area
                                                Text(item.name)
                                                    .font(.caption)
                                                    .fontWeight(.semibold)
                                                    .multilineTextAlignment(.center)
                                                    .lineLimit(2)
                                                    .fixedSize(horizontal: false, vertical: true)
                                                    .frame(maxWidth: .infinity)
                                                    .padding(.horizontal, 8)
                                                    .padding(.vertical, 8)
                                                    .background(Color.white)
                                            }
                                            .background(Color.white)
                                            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                                            .overlay(
                                                RoundedRectangle(cornerRadius: 12, style: .continuous)
                                                    .strokeBorder(
                                                        item.rating != nil ? item.rating!.color : Color.gray.opacity(0.15),
                                                        lineWidth: item.rating != nil ? 2.5 : 1
                                                    )
                                            )
                                            .overlay(
                                                Group {
                                                    if let rating = item.rating {
                                                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                                                            .fill(
                                                                LinearGradient(
                                                                    colors: [rating.color.opacity(0.10), .clear],
                                                                    startPoint: .top,
                                                                    endPoint: .center
                                                                )
                                                            )
                                                            .allowsHitTesting(false)
                                                        
                                                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                                                            .fill(
                                                                LinearGradient(
                                                                    colors: [rating.color.opacity(0.10), .clear],
                                                                    startPoint: .bottom,
                                                                    endPoint: .center
                                                                )
                                                            )
                                                            .allowsHitTesting(false)
                                                        
                                                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                                                            .fill(
                                                                LinearGradient(
                                                                    colors: [rating.color.opacity(0.10), .clear],
                                                                    startPoint: .leading,
                                                                    endPoint: .center
                                                                )
                                                            )
                                                            .allowsHitTesting(false)
                                                        
                                                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                                                            .fill(
                                                                LinearGradient(
                                                                    colors: [rating.color.opacity(0.10), .clear],
                                                                    startPoint: .trailing,
                                                                    endPoint: .center
                                                                )
                                                            )
                                                            .allowsHitTesting(false)
                                                    }
                                                }
                                            )
                                        }
                                        .buttonStyle(.plain)
                                    }
                                }
                            }
                        }
                        .padding(16)
                    }
                }
            }
            .searchable(text: $searchText)
            .navigationTitle("Neuhaus Chocolates")
            .toolbar { bubblyToolbar }
        } detail: {
            VStack(spacing: 16) {
                Image(systemName: "sparkles")
                    .font(.system(size: 56))
                    .symbolEffect(.pulse)
                    .foregroundStyle(.pink)
                Text("Pick a chocolate")
                    .font(.title2).bold()
                    .foregroundStyle(.secondary)
            }
        }
    }

    private func sectionHeader(name: String, description: String?) -> some View {
        HStack {
            Text(name).font(.headline)
            Spacer()
            if let desc = description, !desc.isEmpty {
                Image(systemName: "info.circle")
                    .foregroundStyle(.secondary)
                    .help(desc)
            }
        }
    }

    private var bubblyToolbar: some ToolbarContent {
        ToolbarItemGroup(placement: .topBarTrailing) {
            Menu {
                Button("Seed Sample Data", systemImage: "arrow.down.doc") {
                    try? SeedDataLoader.loadSeed(into: modelContext)
                }
                Button("Reset All Ratings", systemImage: "arrow.counterclockwise") {
                    withAnimation(.spring) {
                        for s in sections { for i in s.items { i.rating = nil; i.eaten = false; i.mandatory = false } }
                    }
                    // Persist the reset so it survives app restarts
                    try! modelContext.save()
                }
            } label: {
                Image(systemName: "sparkles")
                    .symbolEffect(.bounce, options: .repeating, value: sections.count)
            }
        }
    }
}

// MARK: - Row
struct ChocolateRow: View {
    @Environment(\.modelContext) private var modelContext
    @Bindable var item: ChocolateItem

    var body: some View {
        HStack(spacing: 12) {
            ThumbnailView(imageURL: item.imageURL, mandatory: item.mandatory)

            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(item.name).font(.headline)
                    if item.eaten { Text("eaten").font(.caption2).padding(4).background(.green.opacity(0.15)).foregroundStyle(.green).clipShape(Capsule()).transition(.scale.combined(with: .opacity)) }
                }
                HStack(spacing: 8) {
                    ForEach(Rating.allCases) { r in
                        Button {
                            withAnimation(.spring) { 
                                // Toggle rating off if clicking the same rating
                                if item.rating == r {
                                    item.rating = nil
                                    item.mandatory = false
                                } else {
                                    item.rating = r
                                    // Auto-mark as eaten if any rating given
                                    item.eaten = true
                                    // Auto-mark as mandatory if highest rating
                                    item.mandatory = (r == .checkPlus)
                                }
                            }
                            try? modelContext.save()
                        } label: {
                            RatingIcon(symbolName: r.symbolName,
                                       isSelected: item.rating == r,
                                       color: r.color,
                                       value: item.rating)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
        .padding(.vertical, 4)
    }
}

private struct RatingIcon: View {
    let symbolName: String
    let isSelected: Bool
    let color: Color
    let value: Rating?

    var body: some View {
        let shouldHighlight = isSelected
        Image(systemName: symbolName)
            .font(.system(size: 20, weight: .semibold))
            .foregroundStyle(shouldHighlight ? .white : .secondary)
            .frame(width: 36, height: 36)
            .background(
                Circle()
                    .fill((shouldHighlight ? color.gradient : Color.gray.opacity(0.1).gradient))
            )
            .shadow(
                color: shouldHighlight ? color.opacity(0.4) : .clear,
                radius: shouldHighlight ? 6 : 0,
                x: 0,
                y: 2
            )
            .scaleEffect(shouldHighlight ? 1.05 : 1.0)
            .animation(.spring(response: 0.3, dampingFraction: 0.6), value: shouldHighlight)
            // Apply a discrete bounce effect only when selected; using a Bool for the value driver.
            .symbolEffect(.bounce, value: shouldHighlight)
    }
}

private struct ThumbnailView: View {
    let imageURL: String?
    let mandatory: Bool

    var body: some View {
        let url = imageURL.flatMap(URL.init(string:))
        ThumbAsyncImage(url: url) { image in
            image
                .resizable()
                .scaledToFit()
        } placeholder: {
            ZStack {
                RoundedRectangle(cornerRadius: 12).fill(.thinMaterial)
                ProgressView()
            }
        }
        .modifier(ThumbBaseStyle(mandatory: mandatory))
    }
}

private struct ThumbBaseStyle: ViewModifier {
    let mandatory: Bool
    func body(content: Content) -> some View {
        content
            .frame(width: 60, height: 60)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .shadow(
                color: mandatory ? .yellow.opacity(0.6) : .black.opacity(0.1),
                radius: mandatory ? 8 : 3,
                x: 0,
                y: 2
            )
            .overlay(alignment: .topLeading) {
                if mandatory {
                    Image(systemName: "star.fill")
                        .foregroundStyle(.yellow)
                        .padding(4)
                        .symbolEffect(.pulse)
                }
            }
    }
}

private struct ThumbAsyncImage<Content: View, Placeholder: View>: View {
    let url: URL?
    let content: (Image) -> Content
    let placeholder: () -> Placeholder

    init(url: URL?, @ViewBuilder content: @escaping (Image) -> Content, @ViewBuilder placeholder: @escaping () -> Placeholder) {
        self.url = url
        self.content = content
        self.placeholder = placeholder
    }

    var body: some View {
        AsyncImage(url: url, scale: 1.0) { phase in
            switch phase {
            case .empty:
                placeholder()
            case .success(let image):
                content(image)
            case .failure:
                ZStack {
                    Color.white
                    Image(systemName: "photo")
                }
            @unknown default:
                placeholder()
            }
        }
    }
}

// MARK: - Detail
struct ChocolateDetailView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Bindable var item: ChocolateItem

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                AsyncImage(url: item.imageURL.flatMap(URL.init(string:))) { phase in
                    switch phase {
                    case .empty:
                        ZStack { Color.white; ProgressView() }
                    case .success(let image):
                        image.resizable().scaledToFit()
                    case .failure:
                        ZStack { Color.white; Image(systemName: "photo") }
                    @unknown default:
                        ZStack { Color.white; ProgressView() }
                    }
                }
                .frame(height: 240)
                .padding(.top)

                Text(item.name).font(.largeTitle).bold()
                if let d = item.descriptionEN { Text(d).font(.body).foregroundStyle(.secondary) }

                HStack(spacing: 16) {
                    ForEach(Rating.allCases) { r in
                        Button {
                            withAnimation(.spring) { 
                                // Toggle rating off if clicking the same rating
                                if item.rating == r {
                                    item.rating = nil
                                    item.mandatory = false
                                } else {
                                    item.rating = r
                                    // Auto-mark as eaten if any rating given
                                    item.eaten = true
                                    // Auto-mark as mandatory if highest rating
                                    item.mandatory = (r == .checkPlus)
                                }
                            }
                            try? modelContext.save()
                        } label: {
                            Label(r.label, systemImage: r.symbolName)
                                .labelStyle(.iconOnly)
                                .font(.title2)
                                .fontWeight(.semibold)
                                .foregroundStyle((item.rating == r) ? .white : .secondary)
                                .frame(width: 50, height: 50)
                                .background(
                                    Circle()
                                        .fill(((item.rating == r) ? r.color.gradient : Color.gray.opacity(0.1).gradient))
                                )
                                .shadow(
                                    color: (item.rating == r) ? r.color.opacity(0.4) : .clear,
                                    radius: (item.rating == r) ? 8 : 0,
                                    x: 0,
                                    y: 2
                                )
                                .scaleEffect((item.rating == r) ? 1.1 : 1.0)
                        }
                        .buttonStyle(.plain)
                        .animation(.spring(response: 0.3, dampingFraction: 0.6), value: item.rating)
                    }
                }

                if !item.allergies.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Allergies").font(.headline)
                        WrapHStack(item.allergies) { tag in
                            Text(tag).padding(.horizontal, 10).padding(.vertical, 6).background(Capsule().fill(Color.orange.opacity(0.15))).foregroundStyle(.orange)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
            .padding()
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar { ToolbarItem(placement: .topBarTrailing) { Button("Done") { dismiss() } } }
    }
}

// MARK: - Wrap helper
struct WrapHStack<Data: RandomAccessCollection, Content: View>: View where Data.Element: Hashable {
    let data: Data
    let content: (Data.Element) -> Content
    init(_ data: Data, @ViewBuilder content: @escaping (Data.Element) -> Content) {
        self.data = data
        self.content = content
    }
    var body: some View {
        let columns = [GridItem(.adaptive(minimum: 80), spacing: 8)]
        LazyVGrid(columns: columns, alignment: .leading, spacing: 8) {
            ForEach(Array(data), id: \.self) { element in
                content(element)
            }
        }
    }
}

#Preview {
    ContentView()
        .modelContainer(for: [ChocolateSection.self, ChocolateItem.self], inMemory: true)
}

