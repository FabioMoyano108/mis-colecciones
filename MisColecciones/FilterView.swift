import SwiftUI

struct FilterView: View {
    @Environment(\.presentationMode) private var presentationMode

    @Binding var nameFilter: String
    @Binding var flavorFilter: String
    @Binding var countryFilter: String
    @Binding var sortBy: String
    @Binding var ascending: Bool

    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("BUSCAR")) {
                    TextField("Nombre...", text: $nameFilter)
                    TextField("Sabor...", text: $flavorFilter)
                    TextField("País...", text: $countryFilter)
                }

                Section(header: Text("ORDENAR POR")) {
                    Picker("Ordenar por", selection: $sortBy) {
                        Text("Nombre").tag("name")
                        Text("Fecha").tag("createdAt")
                        Text("Rating").tag("rating")
                    }
                    .pickerStyle(SegmentedPickerStyle())

                    Picker("Dirección", selection: $ascending) {
                        Text("A → Z").tag(true)
                        Text("Z → A").tag(false)
                    }
                    .pickerStyle(SegmentedPickerStyle())
                }
            }
            .navigationTitle("Buscar y ordenar")
            .navigationBarItems(
                leading: Button("Limpiar") {
                    nameFilter = ""
                    flavorFilter = ""
                    countryFilter = ""
                    sortBy = "createdAt"
                    ascending = true
                    presentationMode.wrappedValue.dismiss()
                }
                .foregroundColor(.secondary),
                trailing: Button("Aplicar") {
                    presentationMode.wrappedValue.dismiss()
                }
                .foregroundColor(.green)
            )
        }
    }
}
