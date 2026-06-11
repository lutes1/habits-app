import SwiftUI
import CommonUI

struct TabBarNewButton: View {
    private let _onTap: () -> Void
    @State private var _isPressed: Bool = false
    
    private let _height: CGFloat = 60
    
    init(onTap: @escaping () -> Void) {
        self._onTap = onTap
    }
    
    var body: some View {
        ZStack {
            Circle()
                .fill(Color.white)
                .frame(width: _height, height: _height)
                .shadow(color: .black.opacity(0.2), radius: 10)
            
            Image(systemName: "plus")
                .themeFont(size: _height / 2.7)
                .foregroundColor(.black)
        }
        .scaleEffect(_isPressed ? 1.2 : 1)
        .animation(.bouncy(duration: 0.5, extraBounce: 0.2), value: _isPressed)
        .simultaneousGesture(
            DragGesture(minimumDistance: 0)
                .onChanged { gesture in
                    _isPressed = true
                }
                .onEnded { gesture in
                    _isPressed = false
                    _onTap()
                }
        )
    }
}

#Preview {
    TabBarNewButton(onTap: { })
}
