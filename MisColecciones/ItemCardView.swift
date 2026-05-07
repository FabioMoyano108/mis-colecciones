import SwiftUI

struct ItemCardView: View {
    @ObservedObject var item: Item

    var coverImage: UIImage? {
        let photos = item.photos as? Set<Photo> ?? []
        let sorted = photos.sorted { $0.order < $1.order }
        if let first = sorted.first, let data = first.imageData {
            return UIImage(data: data)
        }
        return nil
    }

    var body: some View {
        VStack(alignment: .center, spacing: 5) {
            ZStack {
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
                        .overlay(
                            Image(systemName: "photo")
                                .font(.system(size: 28))
                                .foregroundColor(.secondary)
                                .opacity(0.3)
                        )
                }
            }

            Text(item.name ?? "Sin nombre")
                .font(.caption)
                .fontWeight(.medium)
                .foregroundColor(.primary)
                .lineLimit(1)

            Text(item.flavor ?? "")
                .font(.caption2)
                .foregroundColor(.secondary)
                .lineLimit(1)
        }
    }
}
