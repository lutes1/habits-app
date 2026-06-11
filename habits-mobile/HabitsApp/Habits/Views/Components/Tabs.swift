import SwiftUI
import CommonUI
import Core

public protocol TabItemProtocol: Identifiable, CustomStringConvertible {
    var icon: String { get }
}

extension TabItemProtocol {
    public var id: Self { self }
    public var icon: String? { nil }
}


struct SegmentedTabs<Item: TabItemProtocol>: View {
    
    private let tabs: [Item]
    @Binding private var selectedTab: Item.ID
    private let onTabSelected: ((Item.ID) -> Void)?
    @State private var _isPressed: Bool = false
    @Environment(\.theme) var _theme
    @Environment(\.colorScheme) var _colorScheme
    
    @State private var _selectedIndex: Int = 0
    @State private var _tabWidth: CGFloat = 0
    @State private var _dragOffset: CGFloat = 0
    @State private var _isDragging: Bool = false
    @State private var _height: CGFloat = 60
    private var _cornerRadius: CGFloat {
        _height / 2
    }
    
    private var _containerShadow: Color { _colorScheme == .light ? .black : .gray.opacity(0.5) }
    private var _selectionShadow: Color { _colorScheme == .light ? _theme.colorPalette.darkShadowLight : _theme.colorPalette.lightShadowDark }
    private var _containerBackground: Color { _colorScheme == .light ? _theme.colorPalette.unselectedCardBackgroundLight : _theme.colorPalette.unselectedCardBackgroundDark }
    private var _selectedTabBackground: Color { _colorScheme == .light ? .gray.opacity(0.5) : _theme.colorPalette.selectedCardBackgroundDark }
    private let _spacing: CGFloat = 8
    private let _padding: CGFloat = 4

    init(
        tabs: [Item],
        selectedTab: Binding<Item.ID>,
        onTabSelected: ((Item.ID) -> Void)? = nil
    ) {
        self.tabs = tabs
        self._selectedTab = selectedTab
        self.onTabSelected = onTabSelected
    }
    
    var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .leading) {
                Group {
                    _floatingSelectionBackground(containerWidth: geometry.size.width)
                    _backgroundTabs(containerWidth: geometry.size.width)
                        .scaleEffect(_isPressed ? 1.02 : 1)
                }
            }
            .padding(_padding)
            .background {
                RoundedRectangle(cornerRadius: _cornerRadius)
                    .fill(_containerBackground)
            }
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { value in
                        _handleDragChanged(translation: value.translation.width, containerWidth: geometry.size.width)
                    }
                    .onEnded { value in
                        _handleDragEnd(translation: value.translation.width)
                    }
            )
            .onAppear {
                _updateTabWidth(containerWidth: geometry.size.width)
                _updateSelectedIndex()
            }
            .onChange(of: selectedTab) { _, _ in
                _updateSelectedIndex()
            }
            .onChange(of: geometry.size.width) { _, newWidth in
                _updateTabWidth(containerWidth: newWidth)
            }
        }
        .shadow(color: _containerShadow.opacity(0.2), radius: 10)
        .frame(height: _height)
        .scaleEffect(_isPressed ? 1.02 : 1)
        .simultaneousGesture(
            DragGesture(minimumDistance: 0)
                .onChanged { gesture in
                    _isPressed = true
                }
                .onEnded { gesture in
                    _isPressed = false
                }
        )
        .animation(.bouncy(duration: 0.5, extraBounce: 0.1), value: _isPressed)
    }
    
    private func _backgroundTabs(containerWidth: CGFloat) -> some View {
        HStack(spacing: _spacing) {
            ForEach(Array(tabs.enumerated()), id: \.element.id) { index, tab in
                _tabContent(for: tab, isSelected: false)
                    .frame(width: _tabWidth)
                    .contentShape(Rectangle())
                    .onTapGesture {
                        _selectTab(at: index)
                    }
            }
        }
    }
    
    private func _floatingSelectionBackground(containerWidth: CGFloat) -> some View {
        let offset = _calculateSelectionOffset()
        
        return RoundedRectangle(cornerRadius: _cornerRadius)
            .fill(_selectedTabBackground.opacity(_isPressed ? 0.5 : 1))
            .shadow(color: _selectionShadow.opacity(0.2), radius: 4)
            .frame(width: _tabWidth)
            .scaleEffect(_isPressed ? 1.4 : 1)
            .offset(x: offset + _dragOffset)
            .allowsHitTesting(false)
            .animation(.snappy, value: _dragOffset)
    }
    
    private func _tabContent(for tab: Item, isSelected: Bool) -> some View {
        VStack {
            Image(systemName: tab.icon)
                .themeFont(size: 22)
            
            Text(tab.description)
                .themeFont(size: 10)
                .fontWeight(.medium)
                .lineSpacing(4)
        }
        .frame(maxWidth: .infinity)
    }
    
    private func _calculateSelectionOffset() -> CGFloat {
        CGFloat(_selectedIndex) * (_tabWidth + _spacing)
    }
    
    private func _updateTabWidth(containerWidth: CGFloat) {
        let availableWidth = containerWidth - (_padding * 2)
        let totalSpacing = _spacing * CGFloat(tabs.count - 1)
        let calculatedWidth = (availableWidth - totalSpacing) / CGFloat(tabs.count)
        _tabWidth = calculatedWidth
    }
    
    private func _updateSelectedIndex() {
        if let index = tabs.firstIndex(where: { $0.id == selectedTab }) {
            _selectedIndex = index
        }
    }
    
    private func _selectTab(at index: Int) {
        guard index >= 0 && index < tabs.count else {
            return
        }
        
        _selectedIndex = index
        selectedTab = tabs[index].id
        onTabSelected?(tabs[index].id)
    }
    
    private func _handleDragChanged(translation: CGFloat, containerWidth: CGFloat) {
        _isDragging = true
        
        let maxOffset = CGFloat(tabs.count - 1) * (_tabWidth + _spacing)
        let currentBaseOffset = CGFloat(_selectedIndex) * (_tabWidth + _spacing)
        let proposedOffset = currentBaseOffset + translation
        
        _dragOffset = max(0, min(maxOffset, proposedOffset)) - currentBaseOffset
    }
    
    private func _handleDragEnd(translation: CGFloat) {
        _isDragging = false
        
        let currentBaseOffset = CGFloat(_selectedIndex) * (_tabWidth + _spacing)
        let finalOffset = currentBaseOffset + _dragOffset
        
        let newIndex = Int(round(finalOffset / (_tabWidth + _spacing)))
        let clampedIndex = max(0, min(newIndex, tabs.count - 1))
        
        _dragOffset = 0
        if clampedIndex != _selectedIndex {
            _selectTab(at: clampedIndex)
        }
    }
}

#Preview {
    struct PreviewContainer: View {
        @State private var selectedTab2 = AppTab.habits
        
        var body: some View {
            VStack(alignment: .leading) {
                Rectangle()
                    .fill(.clear)
                SegmentedTabs(
                    tabs: [
                        AppTab.habits,
                        AppTab.challenges,
                    ],
                    selectedTab: $selectedTab2
                )
                .padding()
                .frame(width: 250)
            }
        }
    }
    
    return PreviewContainer()
}
