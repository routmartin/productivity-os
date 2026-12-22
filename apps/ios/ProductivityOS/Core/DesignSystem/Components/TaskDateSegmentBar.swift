import SwiftUI

/// Fluid pill segmented control for task temporal segments.
/// Solves native `UISegmentedControl` truncation bugs by using content-adaptive
/// intrinsic sizing and smooth spring animations.
public struct TaskDateSegmentBar: View {
    @Environment(\.colorScheme) private var colorScheme
    @Binding public var selectedSegment: TasksViewModel.DateSegmentFilter
    public let counts: [TasksViewModel.DateSegmentFilter: Int]
    @Namespace private var animation

    private var isDark: Bool {
        colorScheme == .dark
    }

    public init(
        selectedSegment: Binding<TasksViewModel.DateSegmentFilter>,
        counts: [TasksViewModel.DateSegmentFilter: Int]
    ) {
        self._selectedSegment = selectedSegment
        self.counts = counts
    }

    public var body: some View {
        HStack(spacing: 2) {
            ForEach(TasksViewModel.DateSegmentFilter.allCases) { segment in
                let isSelected = selectedSegment == segment
                let count = counts[segment] ?? 0

                Button {
                    withAnimation(AppMotion.spring) {
                        selectedSegment = segment
                    }
                } label: {
                    HStack(spacing: 3) {
                        Text(segment.title)
                            .font(.system(size: 12, weight: isSelected ? .bold : .medium))
                            .lineLimit(1)
                            .minimumScaleFactor(0.75)

                        Text("\(count)")
                            .font(.system(size: 10, weight: .bold, design: .rounded))
                            .padding(.horizontal, 4)
                            .padding(.vertical, 1)
                            .background(
                                isSelected
                                    ? (isDark ? AppColors.nightAccent.opacity(0.15) : AppColors.primary.opacity(0.12))
                                    : (isDark ? AppColors.nightSurfaceElevated : AppColors.canvasSecondary)
                            )
                            .foregroundStyle(
                                isSelected
                                    ? (isDark ? AppColors.nightAccent : AppColors.primary)
                                    : (isDark ? AppColors.nightTextSecondary : AppColors.textTertiary)
                            )
                            .clipShape(Capsule())
                    }
                    .padding(.horizontal, 4)
                    .frame(maxWidth: .infinity)
                    .frame(height: 36)
                    .background {
                        if isSelected {
                            RoundedRectangle(cornerRadius: AppRadius.sm, style: .continuous)
                                .fill(isDark ? AppColors.nightSurfaceElevated : AppColors.surface)
                                .shadow(color: Color.black.opacity(isDark ? 0.2 : 0.08), radius: 4, x: 0, y: 2)
                                .matchedGeometryEffect(id: "active_segment_pill", in: animation)
                        }
                    }
                    .foregroundStyle(
                        isSelected
                            ? (isDark ? AppColors.nightAccent : AppColors.textPrimary)
                            : (isDark ? AppColors.nightTextSecondary : AppColors.textSecondary)
                    )
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityElement(children: .combine)
                .accessibilityLabel("\(segment.title), \(count) tasks")
                .accessibilityAddTraits(isSelected ? [.isSelected, .isButton] : .isButton)
            }
        }
        .padding(3)
        .background(isDark ? AppColors.nightSurface : AppColors.canvasSecondary)
        .clipShape(RoundedRectangle(cornerRadius: AppRadius.md, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: AppRadius.md, style: .continuous)
                .stroke(isDark ? AppColors.nightBorder : AppColors.surfaceBorder, lineWidth: 1)
        )
    }
}

#Preview {
    VStack(spacing: 16) {
        TaskDateSegmentBar(
            selectedSegment: .constant(.today),
            counts: [.today: 2, .upcoming: 0, .backlog: 1, .all: 3]
        )
        TaskDateSegmentBar(
            selectedSegment: .constant(.upcoming),
            counts: [.today: 2, .upcoming: 12, .backlog: 5, .all: 19]
        )
    }
    .padding()
    .background(AppColors.canvas)
}
