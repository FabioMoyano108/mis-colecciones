import SwiftUI
import CoreData

struct CollectionsView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @FetchRequest(
        entity: Collection.entity(),
        sortDescriptors: [NSSortDescriptor(keyPath: \Collection.createdAt, ascending: true)]
    ) private var collections: FetchedResults<Collection>

    @State private var showingNewCollection = false
    @State private var showingDrawer = false

    var body: some View {
        ZStack(alignment: .leading) {
            NavigationView {
                ScrollView {
                    VStack(alignment: .leading, spacing: 20) {

                        if collections.isEmpty {
                            EmptyCollectionsView(onAdd: { showingNewCollection = true })
                        } else {
                            VStack(alignment: .leading, spacing: 10) {
                                Text("MIS COLECCIONES")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                                    .padding(.horizontal)
                                LazyVGrid(
                                    columns: [GridItem(.flexible()), GridItem(.flexible())],
                                    spacing: 12
                                ) {
                                    ForEach(collections, id: \.id) { collection in
                                        NavigationLink(
                                            destination: GalleryView(collection: collection)
                                        ) {
                                            CollectionCardView(collection: collection)
                                        }
                                        .buttonStyle(PlainButtonStyle())
                                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                                    }
                                }
                                .padding(.horizontal)
                            }
                        }
                    }
                    .padding(.top)
                }
                .navigationTitle("Mis colecciones")
                .navigationBarItems(
                    leading: Button(action: { showingDrawer = true }) {
                        Image(systemName: "line.horizontal.3")
                            .foregroundColor(.green)
                    },
                    trailing: Button(action: { showingNewCollection = true }) {
                        Image(systemName: "plus")
                            .foregroundColor(.green)
                    }
                )
            }

            // Drawer
            if showingDrawer {
                DrawerView(isOpen: $showingDrawer)
                    .transition(.move(edge: .leading))
                    .zIndex(1)
            }
        }
        .sheet(isPresented: $showingNewCollection) {
            NewCollectionView()
        }
    }
}

struct EmptyCollectionsView: View {
    var onAdd: () -> Void
    var body: some View {
        VStack(spacing: 16) {
            Spacer()
            Image(systemName: "square.stack.3d.up")
                .font(.system(size: 60))
                .foregroundColor(.secondary)
                .opacity(0.3)
            Text("No tenés colecciones todavía")
                .font(.headline)
                .foregroundColor(.primary)
            Text("Creá tu primera colección para empezar.")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
            Button(action: onAdd) {
                HStack {
                    Image(systemName: "plus")
                    Text("Crear la primera")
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
    }
}
