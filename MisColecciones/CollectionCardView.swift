import SwiftUI

struct CollectionCardView: View {
    @ObservedObject var collection: Collection

    var coverImage: UIImage? {
        if let data = collection.coverPhotoData {
            return UIImage(data: data)
        }
        return nil
    }

    var itemCount: Int {
        collection.items?.count ?? 0
    }

    var body: some View {
        VStack(alignment: .center, spacing: 5) {
            if let image = coverImage {
                Image(uiImage: image)
                    .resizable()
                    .aspectRatio(2/3, contentMode: .fill)
                    .frame(maxWidth: .infinity)
                    .clipped()
                    .cornerRadius(10)
            } else {
                RoundedRectangle(cornerRadius: 10)
                    .fill(Color(.systemGray6))
                    .aspectRatio(2/3, contentMode: .fit)
                    .frame(maxWidth: .infinity)
                    .overlay(
                        Image(systemName: "cube.box")
                            .font(.system(size: 28))
                            .foregroundColor(.secondary)
                            .opacity(0.3)
                    )
            }

            Text(collection.name ?? "Sin nombre")
                .font(.caption)
                .fontWeight(.medium)
                .foregroundColor(.primary)
                .lineLimit(1)

            Text("\(itemCount) \(collection.objectType ?? "objetos")")
                .font(.caption2)
                .foregroundColor(.secondary)
        }
    }
}
