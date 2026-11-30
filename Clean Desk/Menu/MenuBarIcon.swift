import AppKit

/// The symbol Clean Desk shows in the menu bar. Each choice is a pair: one symbol while the desktop is
/// showing and one while it is hidden, so the menu bar always says which state you are in.
enum MenuBarIcon: String, CaseIterable, Identifiable {
    case grid, lamp, desktop, eye, squares, dots, wand, star, moon, dot

    static let standard = MenuBarIcon.grid

    var id: String { rawValue }

    var name: String {
        switch self {
        case .grid: "Grid"
        case .lamp: "Desk Lamp"
        case .desktop: "Desktop"
        case .eye: "Eye"
        case .squares: "Squares"
        case .dots: "Dots"
        case .wand: "Wand"
        case .star: "Star"
        case .moon: "Moon"
        case .dot: "Dot"
        }
    }

    /// The symbol while desktop icons are showing.
    var shownSymbol: String {
        switch self {
        case .grid: "rectangle.grid.2x2"
        case .lamp: "lamp.desk"
        case .desktop: "menubar.dock.rectangle"
        case .eye: "eye"
        case .squares: "square.grid.3x3"
        case .dots: "circle.grid.2x2"
        case .wand: "wand.and.stars.inverse"
        case .star: "star"
        case .moon: "moon"
        case .dot: "circle"
        }
    }

    /// The symbol while the desktop is hidden.
    var hiddenSymbol: String {
        switch self {
        case .grid: "sparkles"
        case .lamp: "lamp.desk.fill"
        case .desktop: "menubar.rectangle"
        case .eye: "eye.slash"
        case .squares: "square"
        case .dots: "circle"
        case .wand: "wand.and.stars"
        case .star: "star.fill"
        case .moon: "moon.fill"
        case .dot: "circle.fill"
        }
    }

    func symbol(hidden: Bool) -> String {
        hidden ? hiddenSymbol : shownSymbol
    }

    /// A template image for the status item, falling back to the standard icon if this Mac's
    /// symbol set lacks the chosen one.
    func image(hidden: Bool) -> NSImage? {
        let description = hidden ? "Desktop hidden" : "Desktop shown"
        let image = NSImage(systemSymbolName: symbol(hidden: hidden), accessibilityDescription: description)
            ?? NSImage(systemSymbolName: Self.standard.symbol(hidden: hidden), accessibilityDescription: description)
        image?.isTemplate = true
        return image
    }
}
