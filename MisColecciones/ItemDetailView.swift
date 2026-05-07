import SwiftUI

struct ItemDetailView: View {
    @ObservedObject var item: Item
    @State private var showingEdit = false
    @State private var currentPhotoIndex = 0

    var photos: [Photo] {
        let set = item.photos as? Set<Photo> ?? []
        return set.sorted { $0.order < $1.order }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {

                // CARRUSEL DE FOTOS
                if photos.isEmpty {
                    Rectangle()
                        .fill(Color(.systemGray6))
                        .aspectRatio(2/3, contentMode: .fit)
                        .overlay(
                            Image(systemName: "photo")
                                .font(.system(size: 40))
                                .foregroundColor(.secondary)
                                .opacity(0.3)
                        )
                } else {
                    ZStack(alignment: .bottom) {
                        if let data = photos[currentPhotoIndex].imageData,
                           let image = UIImage(data: data) {
                            Image(uiImage: image)
                                .resizable()
                                .aspectRatio(2/3, contentMode: .fit)
                                .frame(maxWidth: .infinity)
                                .clipped()
                        }

                        // Flechas navegacion
                        if photos.count > 1 {
                            HStack {
                                Button(action: {
                                    if currentPhotoIndex > 0 {
                                        currentPhotoIndex -= 1
                                    }
                                }) {
                                    Image(systemName: "chevron.left")
                                        .foregroundColor(.white)
                                        .padding(10)
                                        .background(Color.black.opacity(0.35))
                                        .clipShape(Circle())
                                }
                                .opacity(currentPhotoIndex == 0 ? 0.3 : 1)
                                .padding(.leading, 10)

                                Spacer()

                                Button(action: {
                                    if currentPhotoIndex < photos.count - 1 {
                                        currentPhotoIndex += 1
                                    }
                                }) {
                                    Image(systemName: "chevron.right")
                                        .foregroundColor(.white)
                                        .padding(10)
                                        .background(Color.black.opacity(0.35))
                                        .clipShape(Circle())
                                }
                                .opacity(currentPhotoIndex == photos.count - 1 ? 0.3 : 1)
                                .padding(.trailing, 10)
                            }

                            // Puntitos
                            HStack(spacing: 5) {
                                ForEach(0..<photos.count, id: \.self) { index in
                                    Circle()
                                        .fill(index == currentPhotoIndex ? Color.white : Color.white.opacity(0.4))
                                        .frame(width: 6, height: 6)
                                }
                            }
                            .padding(.bottom, 10)
                        }
                    }
                }

                // CAMPOS
                VStack(alignment: .leading, spacing: 12) {

                    Text(item.name ?? "Sin nombre")
                        .font(.title3)
                        .fontWeight(.semibold)

                    Divider()

                    HStack(alignment: .top) {
                        VStack(alignment: .leading, spacing: 3) {
                            Text("SABOR")
                                .font(.caption2)
                                .foregroundColor(.secondary)
                            Text(item.flavor ?? "-")
                                .font(.subheadline)
                        }
                        Spacer()
                        VStack(alignment: .leading, spacing: 3) {
                            Text("PAÍS")
                                .font(.caption2)
                                .foregroundColor(.secondary)
                            Text(item.country ?? "-")
                                .font(.subheadline)
                        }
                        Spacer()
                    }

                    Divider()

                    VStack(alignment: .leading, spacing: 3) {
                        Text("RATING")
                            .font(.caption2)
                            .foregroundColor(.secondary)
                        HStack(spacing: 4) {
                            StarRatingView(rating: item.rating, interactive: false, onRatingChanged: nil)
                            Text(String(format: "%.1f / 5", item.rating))
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }

                    Divider()

                    VStack(alignment: .leading, spacing: 3) {
                        Text("NOTAS")
                            .font(.caption2)
                            .foregroundColor(.secondary)
                        Text(item.notes ?? "-")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                .padding()
            }
        }
        .navigationBarItems(
            trailing: Button("Editar") {
                showingEdit = true
            }
            .foregroundColor(.green)
        )
        .sheet(isPresented: $showingEdit) {
            EditItemView(item: item)
                .environment(\.managedObjectContext, PersistenceController.shared.container.viewContext)
        }
    }
}
