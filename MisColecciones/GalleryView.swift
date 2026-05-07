import SwiftUI
import CoreData

enum GallerySheet {
    case newItem
    case filter
}

struct GalleryView: View {
    @ObservedObject var collection: Collection
    @Environment(\.managedObjectContext) private var viewContext

    @State private var activeSheet: GallerySheet?
    @State private var nameFilter = ""
    @State private var flavorFilter = ""
    @State private var countryFilter = ""
    @State private var sortBy = "createdAt"
    @State private var ascending = true

    var items: [Item] {
        let set = collection.items as? Set<Item> ?? []
        var filtered = Array(set)

        if !nameFilter.isEmpty {
            filtered = filtered.filter {
                ($0.name ?? "").localizedCaseInsensitiveContains(nameFilter)
            }
        }
        if !flavorFilter.isEmpty {
            filtered = filtered.filter {
                ($0.flavor ?? "").localizedCaseInsensitiveContains(flavorFilter)
            }
        }
        if !countryFilter.isEmpty {
            filtered = filtered.filter {
                ($0.country ?? "").localizedCaseInsensitiveContains(countryFilter)
            }
        }

        filtered.sort {
            switch sortBy {
            case "name":
                return ascending
                    ? ($0.name ?? "") < ($1.name ?? "")
                    : ($0.name ?? "") > ($1.name ?? "")
            case "rating":
                return ascending ? $0.rating < $1.rating : $0.rating > $1.rating
            default:
                return ascending
                    ? ($0.createdAt ?? Date()) < ($1.createdAt ?? Date())
                    : ($0.createdAt ?? Date()) > ($1.createdAt ?? Date())
            }
        }

        return filtered
    }

    var hasActiveFilters: Bool {
        !nameFilter.isEmpty || !flavorFilter.isEmpty || !countryFilter.isEmpty
    }

    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            ScrollView {
                if items.isEmpty && !hasActiveFilters {
                    EmptyGalleryView(onAdd: { activeSheet = .newItem })
                } else if items.isEmpty && hasActiveFilters {
                    VStack(spacing: 16) {
                        Spacer()
                        Image(systemName: "magnifyingglass")
                            .font(.system(size: 50))
                            .foregroundColor(.secondary)
                            .opacity(0.3)
                        Text("Sin resultados")
                            .font(.headline)
                        Text("No hay objetos que coincidan con tu búsqueda.")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 40)
                        Spacer()
                    }
                    .padding(.top, 80)
                } else {
                    LazyVGrid(
                        columns: [GridItem(.flexible()), GridItem(.flexible())],
                        spacing: 12
                    ) {
                        ForEach(items, id: \.id) { item in
                            NavigationLink(destination: ItemDetailView(item: item)) {
                                ItemCardView(item: item)
                            }
                            .buttonStyle(PlainButtonStyle())
                        }
                    }
                    .padding()
                }
            }

            // FAB
            Button(action: {
                print("FAB tapped")
                activeSheet = .newItem
            }) {
                Image(systemName: "plus")
                    .font(.system(size: 22, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(width: 56, height: 56)
                    .background(Color.green)
                    .clipShape(Circle())
                    .shadow(radius: 4)
            }
            .padding(20)
        }
        .navigationTitle(collection.name ?? "Colección")
        .navigationBarItems(
            trailing: ZStack(alignment: .topTrailing) {
                Button(action: { activeSheet = .filter }) {
                    Image(systemName: "line.horizontal.3.decrease.circle")
                        .foregroundColor(.green)
                }
                if hasActiveFilters {
                    Circle()
                        .fill(Color.green)
                        .frame(width: 8, height: 8)
                        .offset(x: 6, y: -4)
                }
            }
        )
        .sheet(item: Binding(
            get: { activeSheet },
            set: { activeSheet = $0 }
        )) { sheet in
            switch sheet {
            case .newItem:
                NewItemView(collection: collection)
                    .environment(\.managedObjectContext, viewContext)
            case .filter:
                FilterView(
                    nameFilter: $nameFilter,
                    flavorFilter: $flavorFilter,
                    countryFilter: $countryFilter,
                    sortBy: $sortBy,
                    ascending: $ascending
                )
            }
        }
    }
}

extension GallerySheet: Identifiable {
    var id: Int {
        switch self {
        case .newItem: return 0
        case .filter: return 1
        }
    }
}

struct EmptyGalleryView: View {
    var onAdd: () -> Void
    var body: some View {
        VStack(spacing: 16) {
            Spacer()
            Image(systemName: "photo.on.rectangle")
                .font(.system(size: 60))
                .foregroundColor(.secondary)
                .opacity(0.3)
            Text("Tu colección está vacía")
                .font(.headline)
            Text("Todavía no hay nada acá. Empezá agregando tu primer objeto.")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
            Button(action: onAdd) {
                HStack {
                    Image(systemName: "plus")
                    Text("Agregar el primero")
                }
                .foregroundColor(.white)
                .padding(.horizontal, 24)
                .padding(.vertical, 12)
                .background(Color.green)
                .cornerRadius(12)
            }
            Spacer()
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 60)
    }
}
