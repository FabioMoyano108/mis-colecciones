import SwiftUI
import CoreData

struct EditItemView: View {
    @ObservedObject var item: Item
    @Environment(\.managedObjectContext) private var viewContext
    @Environment(\.presentationMode) private var presentationMode

    @State private var name: String = ""
    @State private var flavor: String = ""
    @State private var country: String = ""
    @State private var rating: Double = 0.0
    @State private var notes: String = ""
    @State private var photos: [Photo] = []
    @State private var newImages: [UIImage] = []
    @State private var showingImagePicker = false
    @State private var hasChanges = false
    @State private var showingDiscardAlert = false
    @State private var showingDeleteAlert = false

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {

                    // FOTOS
                    VStack(alignment: .leading, spacing: 8) {
                        Text("FOTOS")
                            .font(.caption)
                            .foregroundColor(.secondary)
                            .padding(.horizontal)
                        Text("(la primera es la principal)")
                            .font(.caption2)
                            .foregroundColor(.secondary)
                            .padding(.horizontal)
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 10) {
                                // Fotos existentes
                                ForEach(photos.indices, id: \.self) { index in
                                    ZStack(alignment: .topTrailing) {
                                        if let data = photos[index].imageData,
                                           let image = UIImage(data: data) {
                                            Image(uiImage: image)
                                                .resizable()
                                                .scaledToFill()
                                                .frame(width: 80, height: 120)
                                                .clipped()
                                                .cornerRadius(8)
                                                .overlay(
                                                    index == 0 ?
                                                    VStack {
                                                        Spacer()
                                                        Text("principal")
                                                            .font(.system(size: 9))
                                                            .foregroundColor(.green)
                                                            .padding(.bottom, 4)
                                                    } : nil
                                                )
                                        }
                                        if index != 0 {
                                            Button(action: {
                                                viewContext.delete(photos[index])
                                                photos.remove(at: index)
                                                hasChanges = true
                                            }) {
                                                Image(systemName: "xmark.circle.fill")
                                                    .foregroundColor(.gray)
                                                    .background(Color.white.clipShape(Circle()))
                                            }
                                            .offset(x: 6, y: -6)
                                        }
                                    }
                                }

                                // Fotos nuevas
                                ForEach(newImages.indices, id: \.self) { index in
                                    ZStack(alignment: .topTrailing) {
                                        Image(uiImage: newImages[index])
                                            .resizable()
                                            .scaledToFill()
                                            .frame(width: 80, height: 120)
                                            .clipped()
                                            .cornerRadius(8)
                                        Button(action: {
                                            newImages.remove(at: index)
                                        }) {
                                            Image(systemName: "xmark.circle.fill")
                                                .foregroundColor(.gray)
                                                .background(Color.white.clipShape(Circle()))
                                        }
                                        .offset(x: 6, y: -6)
                                    }
                                }

                                // Botón agregar
                                Button(action: { showingImagePicker = true }) {
                                    VStack(spacing: 6) {
                                        Image(systemName: "plus")
                                            .font(.system(size: 22))
                                            .foregroundColor(.secondary)
                                        Text("Agregar")
                                            .font(.caption2)
                                            .foregroundColor(.secondary)
                                    }
                                    .frame(width: 80, height: 120)
                                    .background(Color(.systemGray6))
                                    .cornerRadius(8)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 8)
                                            .stroke(style: StrokeStyle(lineWidth: 1.5, dash: [5]))
                                            .foregroundColor(.secondary)
                                    )
                                }
                            }
                            .padding(.horizontal)
                        }
                    }

                    // CAMPOS
                    VStack(spacing: 16) {
                        FormFieldView(label: "NOMBRE", placeholder: "Ej: Monster Ultra Rosa", text: $name)
                            .onChange(of: name) { _ in hasChanges = true }

                        HStack(spacing: 12) {
                            FormFieldView(label: "SABOR", placeholder: "Ej: Frambuesa", text: $flavor)
                                .onChange(of: flavor) { _ in hasChanges = true }
                            FormFieldView(label: "PAÍS", placeholder: "Ej: Argentina", text: $country)
                                .onChange(of: country) { _ in hasChanges = true }
                        }

                        VStack(alignment: .leading, spacing: 6) {
                            Text("RATING")
                                .font(.caption)
                                .foregroundColor(.secondary)
                            StarRatingView(rating: rating, interactive: true) { newRating in
                                rating = newRating
                                hasChanges = true
                            }
                        }
                        .padding(.horizontal)

                        VStack(alignment: .leading, spacing: 6) {
                            Text("NOTAS")
                                .font(.caption)
                                .foregroundColor(.secondary)
                            TextEditor(text: $notes)
                                .frame(height: 80)
                                .padding(8)
                                .background(Color(.systemGray6))
                                .cornerRadius(8)
                                .onChange(of: notes) { _ in hasChanges = true }
                        }
                        .padding(.horizontal)
                    }

                    // ELIMINAR
                    Button(action: { showingDeleteAlert = true }) {
                        Text("Eliminar \(item.collection?.objectType ?? "objeto")")
                            .foregroundColor(.red)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .overlay(
                                RoundedRectangle(cornerRadius: 10)
                                    .stroke(Color.red.opacity(0.5), lineWidth: 1)
                            )
                    }
                    .padding(.horizontal)
                    .padding(.top, 8)
                }
                .padding(.top)
            }
            .navigationTitle("Editar")
            .navigationBarItems(
                leading: Button("Cancelar") {
                    if hasChanges {
                        showingDiscardAlert = true
                    } else {
                        presentationMode.wrappedValue.dismiss()
                    }
                }
                .foregroundColor(.secondary),
                trailing: Button("Listo") {
                    saveChanges()
                }
                .foregroundColor(.green)
            )
            .onAppear {
                loadData()
            }
            .alert(isPresented: $showingDiscardAlert) {
                Alert(
                    title: Text("Descartar cambios"),
                    message: Text("Si salís ahora vas a perder los cambios que hiciste."),
                    primaryButton: .default(Text("Seguir editando")),
                    secondaryButton: .destructive(Text("Descartar")) {
                        presentationMode.wrappedValue.dismiss()
                    }
                )
            }
            .sheet(isPresented: $showingImagePicker) {
                ImagePicker(selectedImages: $newImages)
            }
        }
        .actionSheet(isPresented: $showingDeleteAlert) {
            ActionSheet(
                title: Text("Eliminar \(item.name ?? "objeto")"),
                message: Text("Esta acción no se puede deshacer."),
                buttons: [
                    .destructive(Text("Eliminar")) {
                        deleteItem()
                    },
                    .cancel()
                ]
            )
        }
    }

    func loadData() {
        name = item.name ?? ""
        flavor = item.flavor ?? ""
        country = item.country ?? ""
        rating = item.rating
        notes = item.notes ?? ""
        let set = item.photos as? Set<Photo> ?? []
        photos = set.sorted { $0.order < $1.order }
    }

    func saveChanges() {
        item.name = name.trimmingCharacters(in: .whitespaces)
        item.flavor = flavor.trimmingCharacters(in: .whitespaces)
        item.country = country.trimmingCharacters(in: .whitespaces)
        item.rating = rating
        item.notes = notes.trimmingCharacters(in: .whitespaces)

        let currentMax = photos.map { Int($0.order) }.max() ?? -1
        for (index, image) in newImages.enumerated() {
            let photo = Photo(context: viewContext)
            photo.id = UUID()
            photo.imageData = image.jpegData(compressionQuality: 0.8)
            photo.order = Int16(currentMax + index + 1)
            photo.item = item
        }

        // Actualizar portada de la colección
        if let collection = item.collection {
            let updatedPhotos = (item.photos as? Set<Photo> ?? []).sorted { $0.order < $1.order }
            if let first = updatedPhotos.first {
                collection.coverPhotoData = first.imageData
            }
        }

        PersistenceController.shared.save()
        presentationMode.wrappedValue.dismiss()
    }

    func deleteItem() {
        let collection = item.collection
        viewContext.delete(item)

        // Actualizar portada si era la primera foto
        if let collection = collection {
            let remaining = (collection.items as? Set<Item> ?? [])
                .sorted { ($0.createdAt ?? Date()) < ($1.createdAt ?? Date()) }
            if let firstItem = remaining.first {
                let photos = (firstItem.photos as? Set<Photo> ?? []).sorted { $0.order < $1.order }
                collection.coverPhotoData = photos.first?.imageData
            } else {
                collection.coverPhotoData = nil
            }
        }

        PersistenceController.shared.save()
        presentationMode.wrappedValue.dismiss()
    }
}
