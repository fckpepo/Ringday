import SwiftUI
import UIKit
import RingdayKit

struct EventDetailView: View {
    @Environment(CountdownLibrary.self) private var library
    @Environment(EntitlementStore.self) private var entitlements
    var eventID: UUID
    @Binding var paywall: PaywallReason?
    var highlightShare: Bool
    @State private var showEditor = false
    @State private var confetti = false
    @State private var celebrateToken = 0
    @State private var checklistTitle = ""
    @State private var confirmDelete = false
    @State private var showShare = false
    @State private var didOpenShare = false
    @State private var clockTick = Date.now
    @Environment(\.dismiss) private var dismiss

    private var event: CountdownEvent? { library.event(id: eventID) }

    var body: some View {
        Group {
            if let event {
                content(event)
            } else {
                ContentUnavailableView(L10n.widgetEmpty, systemImage: "calendar")
            }
        }
    }

    private func content(_ event: CountdownEvent) -> some View {
        let _ = clockTick
        let model = library.faceModel(for: event)
        let reading = library.reading(for: event)
        let palette = EventPalette.named(event.paletteID)
        return ScrollView {
            VStack(spacing: 22) {
                hero(event, model: model, reading: reading, palette: palette)
                if event.kind == .countdown {
                    unitControl(palette)
                    checklist(event)
                }
                shareButton
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)
            .padding(.bottom, 32)
        }
        .safeAreaPadding(.bottom, 12)
        .background(alignment: .top) {
            ZStack(alignment: .top) {
                tintedBackdrop(event, palette: palette)
                ConfettiView(active: confetti, colors: confettiColors(event))
            }
        }
        .toolbarBackground(.hidden, for: .navigationBar)
        .navigationTitle(event.name)
        .navigationBarTitleDisplayMode(.inline)
        .ringdayScrollToolbar()
        .sensoryFeedback(.success, trigger: celebrateToken)
        .toolbar {
            ToolbarItemGroup(placement: .topBarTrailing) {
                Button(L10n.edit) { showEditor = true }
                    .accessibilityLabel(L10n.edit)
                    .accessibilityIdentifier("event.edit")
                Menu {
                    Button(role: .destructive) { confirmDelete = true } label: {
                        Label(L10n.delete, systemImage: "trash")
                    }
                    .accessibilityIdentifier("event.delete")
                } label: {
                    Label(L10n.more, systemImage: "ellipsis.circle")
                        .labelStyle(.iconOnly)
                }
                .accessibilityIdentifier("event.more")
            }
        }
        .confirmationDialog(L10n.deleteConfirm, isPresented: $confirmDelete, titleVisibility: .visible) {
            Button(L10n.delete, role: .destructive) {
                library.delete(id: event.id)
                dismiss()
            }
            .accessibilityIdentifier("event.delete.confirm")
        }
        .sheet(isPresented: $showEditor) {
            NavigationStack {
                EventEditorView(eventID: event.id, paywall: $paywall)
            }
        }
        .sheet(isPresented: $showShare) {
            NavigationStack {
                ScrollView {
                    ShareCardView(model: model, showsWatermark: FeatureGate.showsWatermark(isUnlocked: entitlements.hasAccess))
                        .frame(maxWidth: .infinity)
                        .padding(.top, 12)
                    ShareExportButton(model: model, showsWatermark: FeatureGate.showsWatermark(isUnlocked: entitlements.hasAccess))
                        .padding(.horizontal, 20)
                        .padding(.bottom, 24)
                }
                .navigationTitle(L10n.share)
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button(L10n.cancel) { showShare = false }
                    }
                }
            }
        }
        .onAppear {
            if highlightShare, !didOpenShare {
                didOpenShare = true
                showShare = true
                library.noteShare()
            }
            guard library.shouldCelebrate(event) else { return }
            confetti = true
            celebrateToken += 1
            library.markCelebrated(id: event.id)
        }
        .task(id: event.id) {
            while !Task.isCancelled {
                let reading = library.reading(for: event)
                let until = reading.target.timeIntervalSinceNow
                let delay = reading.usesClock ? min(30, max(1, until)) : 60
                try? await Task.sleep(nanoseconds: UInt64(delay * 1_000_000_000))
                if Task.isCancelled { return }
                clockTick = .now
            }
        }
    }

    @ScaledMetric(relativeTo: .largeTitle) private var ringSide: CGFloat = 228
    @ScaledMetric(relativeTo: .largeTitle) private var heroNumberSize: CGFloat = 68

    private func hero(_ event: CountdownEvent, model: CountdownFaceModel, reading: CountdownReading, palette: EventPalette) -> some View {
        let presentation = model.presentation
        let percent = Int((min(1, max(0, presentation.progress)) * 100).rounded())
        let created = event.createdAt.formatted(date: .abbreviated, time: .omitted)
        let when = reading.target.formatted(date: .abbreviated, time: event.hasTime ? .shortened : .omitted)
        let countUpMark = reading.nextMilestoneYears > 0
            ? L10n.countUpYears(reading.nextMilestoneYears)
            : L10n.countUpElapsed(max(reading.nextMilestoneElapsed, 1))
        let nextMark = reading.nextMilestoneDate?.formatted(date: .abbreviated, time: .omitted) ?? ""
        let countUpFooter = nextMark.isEmpty
            ? L10n.daysBefore(max(reading.nextMilestoneElapsed - max(reading.days, 0), 0))
            : nextMark
        let design = model.theme.fontDesign
        return VStack(spacing: 18) {
            SymbolBadge(symbolRaw: event.symbolRaw, font: .system(size: 52))
                .accessibilityHidden(true)
            ZStack {
                ProgressRing(progress: presentation.progress, color: palette.color, lineWidth: 12)
                    .accessibilityHidden(true)
                VStack(spacing: 0) {
                    if presentation.showsToday {
                        Text(presentation.kicker)
                            .font(.system(size: heroNumberSize * 0.46, weight: .heavy, design: design))
                            .multilineTextAlignment(.center)
                            .minimumScaleFactor(0.4)
                            .lineLimit(3)
                    } else if let target = presentation.timerTarget {
                        if !presentation.kicker.isEmpty {
                            Text(presentation.kicker)
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(.secondary)
                                .lineLimit(1)
                                .minimumScaleFactor(0.7)
                        }
                        Text(target, style: .timer)
                            .font(.system(size: heroNumberSize * 0.62, weight: .heavy, design: design))
                            .monospacedDigit()
                            .minimumScaleFactor(0.35)
                            .lineLimit(1)
                            .contentTransition(.numericText())
                    } else {
                        if !presentation.kicker.isEmpty {
                            Text(presentation.kicker)
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(.secondary)
                                .lineLimit(1)
                                .minimumScaleFactor(0.7)
                        }
                        Text(detailNumber(presentation))
                            .font(.system(size: heroNumberSize, weight: .heavy, design: design))
                            .monospacedDigit()
                            .minimumScaleFactor(0.35)
                            .lineLimit(1)
                            .contentTransition(.numericText())
                            .animation(.snappy, value: presentation.number)
                        if !presentation.unit.isEmpty {
                            Text(presentation.unit)
                                .font(.title3.weight(.semibold))
                                .foregroundStyle(.secondary)
                                .lineLimit(1)
                                .minimumScaleFactor(0.6)
                        }
                    }
                }
                .padding(.horizontal, 28)
            }
            .frame(width: ringSide, height: ringSide)
            .frame(maxWidth: .infinity)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(presentation.sentence)
            .accessibilityIdentifier("event.detail.number")

            if presentation.kind == .countUp {
                Text(presentation.phrase)
                    .font(.title3.weight(.semibold))
                    .multilineTextAlignment(.center)
                    .minimumScaleFactor(0.7)
                    .lineLimit(3)
                if !presentation.sinceLine.isEmpty {
                    Text(presentation.sinceLine)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                        .minimumScaleFactor(0.7)
                        .lineLimit(2)
                }
            }

            VStack(alignment: .leading, spacing: 8) {
                Text(presentation.kind == .countUp ? L10n.countUpNext(countUpMark) : L10n.waitProgress(percent))
                    .font(.subheadline.weight(.semibold))
                    .monospacedDigit()
                    .frame(maxWidth: .infinity, alignment: .leading)
                GeometryReader { geo in
                    let width = max(0, geo.size.width * min(1, max(0, presentation.progress)))
                    ZStack(alignment: .leading) {
                        Capsule().fill(palette.color.opacity(0.18))
                        Capsule().fill(palette.color).frame(width: width)
                    }
                }
                .frame(height: 6)
                .accessibilityHidden(true)
                HStack(alignment: .firstTextBaseline) {
                    if presentation.kind == .countUp {
                        Spacer(minLength: 0)
                        Text(countUpFooter)
                            .multilineTextAlignment(.trailing)
                    } else {
                        Text(L10n.createdOn(created))
                        Spacer(minLength: 8)
                        Text(when)
                            .multilineTextAlignment(.trailing)
                    }
                }
                .font(.caption)
                .foregroundStyle(.secondary)
            }
            .accessibilityElement(children: .combine)
        }
    }

    private func detailNumber(_ presentation: CountdownPresentation) -> String {
        if let clock = presentation.clockText { return clock }
        return String(presentation.number ?? 0)
    }

    private func unitControl(_ palette: EventPalette) -> some View {
        HStack(spacing: 4) {
            ForEach(DisplayUnit.allCases) { unit in
                let selected = library.unit == unit
                Button {
                    library.setUnit(unit)
                } label: {
                    Text(L10n.unitName(unit))
                        .font(.subheadline.weight(selected ? .semibold : .regular))
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 8)
                        .background {
                            if selected {
                                Capsule().fill(palette.color.opacity(0.28))
                            }
                        }
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(selected ? .isSelected : [])
            }
        }
        .padding(4)
        .ringdayGlass(in: Capsule())
        .frame(maxWidth: 420)
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .contain)
        .accessibilityLabel(L10n.unitToggle)
        .accessibilityIdentifier("unit.toggle")
        .sensoryFeedback(.selection, trigger: library.unit)
    }

    @ViewBuilder
    private func tintedBackdrop(_ event: CountdownEvent, palette: EventPalette) -> some View {
        let wash = LinearGradient(
            colors: [palette.color.opacity(0.4), palette.secondary.opacity(0.16), Color(uiColor: .systemBackground)],
            startPoint: .top,
            endPoint: .bottom
        )
        ZStack(alignment: .top) {
            if let path = event.photoRelativePath, let data = PhotoStore.data(relativePath: path), let photo = image(data) {
                photo
                    .resizable()
                    .scaledToFill()
                    .frame(maxWidth: .infinity)
                    .frame(height: 560)
                    .clipped()
                    .overlay { wash }
                    .allowsHitTesting(false)
            }
            wash
                .frame(height: 560)
                .opacity(event.photoRelativePath == nil ? 1 : 0.72)
        }
        .frame(maxWidth: .infinity)
        .ignoresSafeArea(edges: .top)
    }

    private var shareButton: some View {
        Button {
            showShare = true
            library.noteShare()
        } label: {
            Label(L10n.share, systemImage: "square.and.arrow.up")
                .frame(maxWidth: .infinity)
        }
        .ringdayGlassButton(prominent: true)
        .accessibilityIdentifier("share.open")
    }

    private func checklist(_ event: CountdownEvent) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(L10n.checklist)
                .font(.headline)
            if !entitlements.hasAccess {
                Button {
                    paywall = .checklist
                } label: {
                    Label(L10n.checklistLocked, systemImage: "lock.fill")
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .ringdayGlassButton()
                .accessibilityIdentifier("checklist.add")
            } else if event.checklistSorted.isEmpty && checklistTitle.isEmpty {
                Text(L10n.checklistEmpty)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                addRow(event)
            } else {
                ForEach(event.checklistSorted, id: \.id) { item in
                    Button {
                        library.toggleChecklist(eventID: event.id, itemID: item.id)
                    } label: {
                        HStack {
                            Image(systemName: item.isDone ? "checkmark.circle.fill" : "circle")
                            Text(item.title)
                                .strikethrough(item.isDone)
                            Spacer()
                        }
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("checklist.toggle")
                }
                addRow(event)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .ringdayGlass(in: RoundedRectangle(cornerRadius: 20, style: .continuous))
    }

    private func addRow(_ event: CountdownEvent) -> some View {
        HStack {
            TextField(L10n.checklistPlaceholder, text: $checklistTitle)
                .accessibilityIdentifier("checklist.add")
            Button(L10n.checklistAdd) {
                library.addChecklistItem(eventID: event.id, title: checklistTitle)
                checklistTitle = ""
            }
            .disabled(checklistTitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
        }
    }

    private func confettiColors(_ event: CountdownEvent) -> [Color] {
        let palette = EventPalette.named(event.paletteID)
        return [palette.color, palette.secondary, .white, Color.accentColor]
    }

    private func image(_ data: Data) -> Image? {
        guard let uiImage = UIImage(data: data) else { return nil }
        return Image(uiImage: uiImage)
    }
}
