import SwiftUI
import CoreData

struct NewItemView: View {
    @ObservedObject var collection: Collection
    @Environment(\.managedObjectContext) private var viewContext
    @Environment(\.presentationMode) private var presentationMode

    @State private var name = ""
    @State private var flavor = ""
    @State private var country = ""
    @State private var rating = 0.0
    @State private var notes = ""
    @State private var selectedImages: [UIImage] = []
    @State private var showingImagePicker = false
    @State private var hasChanges = false
    @State private var showingDiscardAlert = false

    var canSave: Bool {
        !name.trimmingCharacters(in: .whitespaces).isEmpty &&
        !flavor.trimmingCharacters(in: .whitespaces).isEmpty &&
        !country.trimmingCharacters(in: .whitespaces).isEmpty
    }

    var body: some View {
        print("NewItemView body called")
        return NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {

                    // FOTOS
                    VStack(alignment: .leading, spacing: 8) {
                        Text("FOTOS")
                            .font(.caption)
                            .foregroundColor(.secondary)
                            .padding(.horizontal)
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 10) {
                                ForEach(selectedImages.indices, id: \.self) { index in
                                    ZStack(alignment: .topTrailing) {
                                        Image(uiImage: selectedImages[index])
                                            .resizable()
                                            .scaledToFill()
                                            .frame(width: 80, height: 120)
                                            .clipped()
                                            .cornerRadius(8)
                                        Button(action: {
                                            selectedImages.remove(at: index)
                                        }) {
                                            Image(systemName: "xmark.circle.fill")
                                                .foregroundColor(.gray)
                                                .background(Color.white.clipShape(Circle()))
                                        }
                                        .offset(x: 6, y: -6)
                                    }
                                }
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
                }
                .padding(.top)
            }
            .navigationTitle("Nueva \(collection.objectType ?? "objeto")")
            .navigationBarItems(
                leading: Button("Cancelar") {
                    if hasChanges {
                        showingDiscardAlert = true
                    } else {
                        presentationMode.wrappedValue.dismiss()
                    }
                }
                .foregroundColor(.secondary),
                trailing: Button("Guardar") {
                    saveItem()
                }
                .foregroundColor(canSave ? .green : .secondary)
                .disabled(!canSave)
            )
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
                ImagePicker(selectedImages: $selectedImages)
            }
        }
    }

    func saveItem() {
        let newItem = Item(context: viewContext)
        newItem.id = UUID()
        newItem.name = name.trimmingCharacters(in: .whitespaces)
        newItem.flavor = flavor.trimmingCharacters(in: .whitespaces)
        newItem.country = country.trimmingCharacters(in: .whitespaces)
        newItem.rating = rating
        newItem.notes = notes.trimmingCharacters(in: .whitespaces)
        newItem.createdAt = Date()
        newItem.collection = collection

        for (index, image) in selectedImages.enumerated() {
            let photo = Photo(context: viewContext)
            photo.id = UUID()
            photo.imageData = image.jpegData(compressionQuality: 0.8)
            photo.order = Int16(index)
            photo.item = newItem
        }

        // Si es la primera foto, la usamos como portada de la colección
        if collection.coverPhotoData == nil, let first = selectedImages.first {
            collection.coverPhotoData = first.jpegData(compressionQuality: 0.8)
        }

        PersistenceController.shared.save()
        presentationMode.wrappedValue.dismiss()
    }
}

struct FormFieldView: View {
    var label: String
    var placeholder: String
    @Binding var text: String

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(label)
                .font(.caption)
                .foregroundColor(.secondary)
            TextField(placeholder, text: $text)
                .padding(10)
                .background(Color(.systemGray6))
                .cornerRadius(8)
        }
        .padding(.horizontal)
    }
}
