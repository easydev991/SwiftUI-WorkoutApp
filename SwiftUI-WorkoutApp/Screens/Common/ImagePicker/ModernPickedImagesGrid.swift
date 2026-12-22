import PhotosUI
import SWDesignSystem
import SwiftUI
import SWUtils

/// Сетка для добавления фотографий с использованием `PhotosPicker`
struct ModernPickedImagesGrid: View {
    @State private var selectedItems = [PhotosPickerItem]()
    @State private var isLoading = false
    let imagesArray: [PickedImageView.Model]
    @Binding var presentedItem: PickedImagesGrid.PresentedItem?
    @Binding var images: [UIImage]
    @Binding var showImagePickerDialog: Bool
    @Binding var showPhotosPicker: Bool
    let selectionLimit: Int
    let deletePhoto: (_ index: Int) -> Void

    var body: some View {
        SectionView(header: .init(header), mode: .regular) {
            VStack(alignment: .leading, spacing: 12) {
                makeSubtitleView(
                    selectionLimit: selectionLimit,
                    isEmpty: images.isEmpty
                )
                makeGridView(
                    items: imagesArray,
                    action: { index, option in
                        switch option {
                        case .addImage:
                            showImagePickerDialog.toggle()
                        case .deleteImage:
                            deletePhoto(index)
                        case let .showDetailImage(uiImage):
                            presentedItem = .viewImage(model: .init(uiImage: uiImage, id: index))
                        }
                    }
                )
            }
        }
        .loadingOverlay(if: isLoading)
        .photosPicker(
            isPresented: $showPhotosPicker,
            selection: $selectedItems,
            matching: .any(of: [.images, .panoramas])
        )
        .task(id: selectedItems) {
            isLoading = true
            do {
                let newImages = try await loadImages(from: selectedItems)
                images.append(contentsOf: newImages)
            } catch {
                SWAlert.shared.presentDefaultUIKit(error)
            }
            selectedItems.removeAll()
            isLoading = false
        }
    }
}

private extension ModernPickedImagesGrid {
    var header: String {
        String.localizedStringWithFormat(
            NSLocalizedString("photoSectionHeader", comment: ""),
            images.count
        )
    }

    @ViewBuilder @MainActor
    func makeSubtitleView(selectionLimit: Int, isEmpty: Bool) -> some View {
        let subtitle = if selectionLimit > 0 {
            if isEmpty {
                String(format: NSLocalizedString("Добавьте фото, максимум %lld", comment: ""), selectionLimit)
            } else {
                String(format: NSLocalizedString("Можно добавить ещё %lld", comment: ""), selectionLimit)
            }
        } else {
            NSLocalizedString("Добавлено максимальное количество фотографий", comment: "")
        }
        Text(subtitle)
            .font(.subheadline)
            .foregroundStyle(Color.swMainText)
            .multilineTextAlignment(.leading)
    }

    @MainActor
    func makeGridView(
        items: [PickedImageView.Model],
        action: @escaping (_ index: Int, _ action: PickedImageView.Action) -> Void
    ) -> some View {
        LazyVGrid(
            columns: .init(
                repeating: .init(.flexible(minimum: 50), spacing: 11),
                count: 3
            ),
            spacing: 12
        ) {
            ForEach(Array(zip(items.indices, items)), id: \.0) { index, model in
                GeometryReader { geo in
                    PickedImageView(
                        model: model,
                        height: geo.size.width,
                        action: { action(index, $0) }
                    )
                }
                .aspectRatio(1, contentMode: .fit)
                .cornerRadius(8)
            }
        }
    }

    func loadImages(from selectedItems: [PhotosPickerItem]) async throws -> [UIImage] {
        try await withThrowingTaskGroup(of: UIImage.self) { group in
            for item in selectedItems {
                group.addTask {
                    guard let data = try await item.loadTransferable(type: Data.self) else {
                        throw ImageError.dataLoadingFailed
                    }
                    guard let image = UIImage(data: data) else {
                        throw ImageError.imageCreationFailed
                    }
                    return image
                }
            }
            var images = [UIImage]()
            for try await image in group {
                images.append(image)
            }
            return images
        }
    }

    enum ImageError: Error, LocalizedError {
        case dataLoadingFailed
        case imageCreationFailed

        var errorDescription: String? {
            switch self {
            case .dataLoadingFailed: NSLocalizedString("Error.Media.ImageLoad", comment: "")
            case .imageCreationFailed: NSLocalizedString("Error.Media.ImageCreation", comment: "")
            }
        }
    }
}

#if DEBUG
@available(iOS 17.0, *)
#Preview("Лимит 10, есть 0") {
    @Previewable @State var presentedItem: PickedImagesGrid.PresentedItem?
    @Previewable @State var showImagePickerDialog = false
    @Previewable @State var showPhotosPicker = false

    ModernPickedImagesGrid(
        imagesArray: [],
        presentedItem: $presentedItem,
        images: .constant([]),
        showImagePickerDialog: $showImagePickerDialog,
        showPhotosPicker: $showPhotosPicker,
        selectionLimit: 10,
        deletePhoto: { _ in }
    )
}
#endif
