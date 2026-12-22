import SWDesignSystem
import SwiftUI

/// Экран для просмотра фотографии
///
/// Можно пожаловаться на фото или удалить его (в некоторых сценариях)
struct PhotoDetailScreen: View {
    @Environment(\.dismiss) private var dismiss
    @State private var showDeleteDialog = false
    @State private var showReportDialog = false
    let model: Model
    let canDelete: Bool
    let reportPhotoClbk: () -> Void
    let deletePhotoClbk: (Int) -> Void

    var body: some View {
        VStack {
            headerView
            PDFViewRepresentable(image: model.uiImage)
        }
        .background(Color.swBackground)
    }
}

extension PhotoDetailScreen {
    struct Model: Identifiable {
        let uiImage: UIImage
        let id: Int
    }

    enum DialogOption {
        case report, delete

        var title: LocalizedStringKey {
            switch self {
            case .report: "Пожаловаться на фото"
            case .delete: "Удалить фото"
            }
        }
    }
}

private extension PhotoDetailScreen {
    var headerView: some View {
        ZStack {
            HStack {
                Button("Закрыть") { dismiss() }
                Spacer()
                trailingButtonView
            }
            .tint(.swAccent)
            .padding(.horizontal)
            Text("Фото")
                .font(.headline)
                .foregroundStyle(Color.swMainText)
        }
        .padding(.vertical)
    }

    @ViewBuilder
    var trailingButtonView: some View {
        if canDelete {
            deleteButtonView
        } else {
            reportButtonView
        }
    }

    var deleteButtonView: some View {
        Button {
            showDeleteDialog = true
        } label: {
            Icons.Regular.trash.imageView
        }
        .confirmationDialog(
            DialogOption.delete.title,
            isPresented: $showDeleteDialog,
            titleVisibility: .hidden
        ) {
            Button(
                DialogOption.delete.title,
                role: .destructive
            ) {
                deletePhotoClbk(model.id)
            }
        }
    }

    var reportButtonView: some View {
        Button {
            showReportDialog = true
        } label: {
            Icons.Regular.exclamation.imageView
        }
        .confirmationDialog(
            DialogOption.report.title,
            isPresented: $showReportDialog,
            titleVisibility: .hidden
        ) {
            Button(
                DialogOption.report.title,
                role: .destructive,
                action: reportPhotoClbk
            )
        }
    }
}

#if DEBUG
#Preview {
    PhotoDetailScreen(
        model: .init(uiImage: .init(), id: 1),
        canDelete: false,
        reportPhotoClbk: {},
        deletePhotoClbk: { _ in }
    )
}
#endif
