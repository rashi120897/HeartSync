import Core
import SwiftUI

/// Direction a profile card leaves the screen.
enum ProfileSwipeDirection {
    case left
    case right
    case upward

    var offset: CGSize {
        switch self {
        case .left:
            CGSize(width: -700, height: 40)
        case .right:
            CGSize(width: 700, height: 40)
        case .upward:
            CGSize(width: 0, height: -900)
        }
    }
}

/// Drag tracking, card offset and rotation, and the left or right swipe decision.
struct ProfileCardGesture: ViewModifier {
    let profileID: UUID
    @Binding var requestedExit: ProfileSwipeDirection?
    let onSwipeLeft: () -> Void
    let onSwipeRight: () -> Void
    let onSuperLike: () -> Void

    @State private var dragOffset: CGSize = .zero
    @State private var isLeaving = false

    private let swipeThreshold: CGFloat = 110

    func body(content: Content) -> some View {
        content
            .offset(dragOffset)
            .rotationEffect(.degrees(Double(dragOffset.width / 18)))
            .gesture(
                DragGesture()
                    .onChanged { value in
                        guard !isLeaving else { return }
                        dragOffset = value.translation
                    }
                    .onEnded { value in
                        finishDrag(translation: value.translation)
                    }
            )
            .onChange(of: requestedExit) { _, direction in
                guard let direction else { return }
                requestedExit = nil
                leave(toward: direction)
            }
            .onChange(of: profileID) { _, _ in
                dragOffset = .zero
                isLeaving = false
            }
    }

    private func finishDrag(translation: CGSize) {
        guard !isLeaving else { return }
        if translation.width <= -swipeThreshold {
            leave(toward: .left)
        } else if translation.width >= swipeThreshold {
            leave(toward: .right)
        } else {
            withAnimation(.spring(response: 0.35, dampingFraction: 0.75)) {
                dragOffset = .zero
            }
        }
    }

    private func leave(toward direction: ProfileSwipeDirection) {
        guard !isLeaving else { return }
        isLeaving = true
        withAnimation(.easeIn(duration: 0.25)) {
            dragOffset = direction.offset
        } completion: {
            switch direction {
            case .left:
                onSwipeLeft()
            case .right:
                onSwipeRight()
            case .upward:
                onSuperLike()
            }
        }
    }
}

extension View {
    func profileCardGesture(
        profileID: UUID,
        requestedExit: Binding<ProfileSwipeDirection?>,
        onSwipeLeft: @escaping () -> Void,
        onSwipeRight: @escaping () -> Void,
        onSuperLike: @escaping () -> Void
    ) -> some View {
        modifier(
            ProfileCardGesture(
                profileID: profileID,
                requestedExit: requestedExit,
                onSwipeLeft: onSwipeLeft,
                onSwipeRight: onSwipeRight,
                onSuperLike: onSuperLike
            )
        )
    }
}
