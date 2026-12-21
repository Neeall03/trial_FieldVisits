import PhotosUI
import SwiftUI
#if canImport(UIKit)
import UIKit
#elseif canImport(AppKit)
import AppKit
#endif

struct PhotoAttachmentPicker: View {
    @Binding var photoData: Data?
    @State private var selectedItem: PhotosPickerItem?

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            PhotosPicker(selection: $selectedItem, matching: .images) {
                Label(photoData == nil ? "Choose photo" : "Change photo", systemImage: "photo")
            }
            .accessibilityIdentifier("shopPhotoPicker")

            if let photoData {
                VisitPhotoThumbnail(data: photoData, height: 130)
                Button("Remove photo", role: .destructive) {
                    self.photoData = nil
                    selectedItem = nil
                }
            }
        }
        .onChange(of: selectedItem) { _, item in
            guard let item else { return }
            Task { photoData = try? await item.loadTransferable(type: Data.self) }
        }
    }
}

struct VisitPhotoThumbnail: View {
    let data: Data
    var height: CGFloat = 150

    @ViewBuilder
    var body: some View {
#if canImport(UIKit)
        if let image = UIImage(data: data) {
            styled(Image(uiImage: image))
        } else {
            Text("Photo preview unavailable")
        }
#elseif canImport(AppKit)
        if let image = NSImage(data: data) {
            styled(Image(nsImage: image))
        } else {
            Text("Photo preview unavailable")
        }
#else
        Text("Photo preview unavailable")
#endif
    }

    private func styled(_ image: Image) -> some View {
        image
            .resizable()
            .scaledToFill()
            .frame(maxWidth: .infinity)
            .frame(height: height)
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            .accessibilityLabel("Shop photo")
    }
}
