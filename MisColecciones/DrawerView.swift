import SwiftUI
import CoreData

struct DrawerView: View {
    @Binding var isOpen: Bool
    @Environment(\.managedObjectContext) private var viewContext
    @FetchRequest(
        entity: Collection.entity(),
        sortDescriptors: [NSSortDescriptor(keyPath: \Collection.createdAt, ascending: true)]
    ) private var collections: FetchedResults<Collection>

    var body: some View {
        ZStack(alignment: .leading) {

            // Overlay oscuro
            Color.black.opacity(0.35)
                .ignoresSafeArea()
                .onTapGesture { isOpen = false }

            // Panel drawer
            HStack(spacing: 0) {
                VStack(alignment: .leading, spacing: 0) {

                    // Header
                    VStack(alignment: .leading) {
                        Text("Mis colecciones")
                            .font(.headline)
                            .foregroundColor(.primary)
                    }
                    .padding()
                    .padding(.top, 40)

                    Divider()

                    ScrollView {
                        VStack(alignment: .leading, spacing: 0) {

                            // Mis colecciones
                            Text("COLECCIONES")
                                .font(.caption2)
                                .foregroundColor(.secondary)
                                .padding(.horizontal)
                                .padding(.top, 12)
                                .padding(.bottom, 4)

                            DrawerItemView(
                                icon: "square.grid.2x2",
                                label: "Mis colecciones",
                                isActive: true
                            ) {
                                isOpen = false
                            }

                            ForEach(collections, id: \.id) { collection in
                                DrawerItemView(
                                    icon: nil,
                                    label: "● \(collection.name ?? "")",
                                    isActive: false
                                ) {
                                    isOpen = false
                                }
                                .padding(.leading, 16)
                            }

                            Divider().padding(.vertical, 8)

                            // General
                            Text("GENERAL")
                                .font(.caption2)
                                .foregroundColor(.secondary)
                                .padding(.horizontal)
                                .padding(.bottom, 4)

                            DrawerItemView(
                                icon: "gearshape",
                                label: "Propiedades",
                                isActive: false
                            ) {
                                isOpen = false
                            }
                        }
                    }

                    Spacer()

                    Divider()

                    Text("v0.1 · Mis colecciones")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                        .padding()
                }
                .frame(width: 260)
                .background(Color(.systemBackground))

                Spacer()
            }
        }
        .ignoresSafeArea()
    }
}

struct DrawerItemView: View {
    var icon: String?
    var label: String
    var isActive: Bool
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 10) {
                if let icon = icon {
                    Image(systemName: icon)
                        .font(.system(size: 14))
                        .foregroundColor(isActive ? .green : .secondary)
                        .frame(width: 20)
                }
                Text(label)
                    .font(.subheadline)
                    .foregroundColor(isActive ? .green : .primary)
                    .fontWeight(isActive ? .medium : .regular)
                Spacer()
            }
            .padding(.horizontal)
            .padding(.vertical, 9)
        }
    }
}
