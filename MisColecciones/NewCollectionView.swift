import SwiftUI
import CoreData

struct NewCollectionView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @Environment(\.presentationMode) private var presentationMode

    @State private var name = ""
    @State private var objectType = ""
    @State private var hasChanges = false
    @State private var showingDiscardAlert = false

    var canSave: Bool {
        !name.trimmingCharacters(in: .whitespaces).isEmpty &&
        !objectType.trimmingCharacters(in: .whitespaces).isEmpty
    }

    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("NOMBRE")) {
                    TextField("Ej: Monsters, Ramenes...", text: $name)
                        .onChange(of: name) { _ in hasChanges = true }
                }

                Section(header: Text("TIPO DE OBJETO"),
                        footer: Text("Aparece como etiqueta en cada objeto de la colección.")) {
                    TextField("Ej: latas, bowls, zapatillas...", text: $objectType)
                        .onChange(of: objectType) { _ in hasChanges = true }
                }
            }
            .navigationTitle("Nueva colección")
            .navigationBarItems(
                leading: Button("Cancelar") {
                    if hasChanges {
                        showingDiscardAlert = true
                    } else {
                        presentationMode.wrappedValue.dismiss()
                    }
                }
                .foregroundColor(.secondary),
                trailing: Button("Crear") {
                    saveCollection()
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
        }
    }

    func saveCollection() {
        let newCollection = Collection(context: viewContext)
        newCollection.id = UUID()
        newCollection.name = name.trimmingCharacters(in: .whitespaces)
        newCollection.objectType = objectType.trimmingCharacters(in: .whitespaces)
        newCollection.createdAt = Date()
        PersistenceController.shared.save()
        presentationMode.wrappedValue.dismiss()
    }
}
