import SWDesignSystem
import SwiftUI
import SWModels

struct ThemeIconScreen: View {
    @Environment(\.analyticsService) private var analytics
    @EnvironmentObject private var defaults: DefaultsService
    @StateObject private var viewModel = ViewModel()

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                themePickerView
                SectionView(header: "Иконка приложения", mode: .regular) {
                    iconsGridView
                        .padding(.top, 12)
                        .buttonStyle(.plain)
                }
            }
            .padding(.horizontal)
        }
        .background(Color.swBackground)
        .navigationTitle("Тема и иконка")
        .navigationBarTitleDisplayMode(.inline)
        .trackScreen(.themeIcon)
    }
}

extension ThemeIconScreen {
    enum IconVariant: String, CaseIterable {
        case primary = "AppIcon"
        case one = "AppIcon1"
        case two = "AppIcon2"
        case three = "AppIcon3"
        case four = "AppIcon4"
        case five = "AppIcon5"
        case six = "AppIcon6"
        case seven = "AppIcon7"
        case eight = "AppIcon8"
        case nine = "AppIcon9"
        case ten = "AppIcon10"

        /// Название альтернативной иконки, для дефолтной иконки всегда `nil`
        var alternateName: String? {
            switch self {
            case .primary: nil
            default: rawValue
            }
        }

        /// Уменьшенная картинка (обычный ассет) для отображения в списке
        var listImage: Image {
            let firstPart = rawValue
            let fullName = "\(firstPart)Small"
            return Image(fullName)
        }

        init(name: String?) {
            self = IconVariant(rawValue: name ?? "") ?? .primary
        }
    }
}

private extension ThemeIconScreen {
    var themePickerView: some View {
        Menu {
            Picker(
                "",
                selection: .init(
                    get: { defaults.appTheme },
                    set: {
                        analytics.log(
                            .userAction(action: .selectTheme(theme: $0.description))
                        )
                        defaults.setAppTheme($0)
                    }
                )
            ) {
                ForEach(AppColorTheme.allCases) {
                    Text($0.description).tag($0)
                }
            }
        } label: {
            ListRowView(
                leadingContent: .text("Тема приложения"),
                trailingContent: .textWithChevron(
                    defaults.appTheme.description
                )
            )
        }
    }

    var iconsGridView: some View {
        LazyVGrid(
            columns: [
                GridItem(
                    .adaptive(minimum: 65),
                    spacing: 16,
                    alignment: .leading
                )
            ],
            spacing: 32
        ) {
            ForEach(IconVariant.allCases, id: \.self) { icon in
                Button {
                    analytics.log(.userAction(action: .selectAppIcon(iconName: icon.rawValue)))
                    Task { await viewModel.setIcon(icon) }
                } label: {
                    makeView(for: icon)
                }
            }
        }
        .accessibilityIdentifier("appIconsGrid")
    }

    func makeView(for icon: IconVariant) -> some View {
        icon
            .listImage
            .resizable()
            .scaledToFit()
            .frame(width: 64, height: 64)
            .clipShape(.rect(cornerRadius: 16))
            .overlay {
                RoundedRectangle(cornerRadius: 16)
                    .strokeBorder(.secondary.opacity(0.5), lineWidth: 1)
            }
            .drawingGroup()
            .overlay(alignment: .topTrailing) {
                if icon == viewModel.currentAppIcon {
                    Image(systemName: "checkmark")
                        .symbolVariant(.circle.fill)
                        .symbolRenderingMode(.palette)
                        .foregroundStyle(.white, .red)
                        .offset(x: 6, y: -6)
                        .transition(.opacity.combined(with: .scale))
                        .accessibilityHidden(true)
                }
            }
            .animation(.default, value: icon == viewModel.currentAppIcon)
    }
}

#if DEBUG
#Preview {
    NavigationStack {
        ThemeIconScreen()
            .environmentObject(DefaultsService(authHelper: MockAuthHelper()))
    }
}
#endif
