import SwiftUI
import UIKit
import FaltamKit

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
        return ScrollView {
            VStack(spacing: 20) {
                ZStack {
                    if let path = model.photoRelativePath, let data = PhotoStore.data(relativePath: path), let image = image(data) {
                        image
                            .resizable()
                            .scaledToFill()
                            .frame(height: 280)
                            .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
                            .overlay { Color.black.opacity(0.28) }
                            .allowsHitTesting(false)
                    }
                    CountdownFace(model: model, family: .hero, vibrant: false, photo: nil)
                        .padding(.horizontal, 8)
                }
                .accessibilityIdentifier("event.detail.number")

                Picker(L10n.unitToggle, selection: unitBinding) {
                    ForEach(DisplayUnit.allCases) { unit in
                        Text(L10n.unitName(unit)).tag(unit)
                    }
                }
                .pickerStyle(.segmented)
                .accessibilityIdentifier("unit.toggle")
                .sensoryFeedback(.selection, trigger: library.unit)

                Text(reading.target.formatted(date: .complete, time: event.hasTime ? .shortened : .omitted))
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                checklist(event)
                shareButton
            }
            .padding(20)
            .padding(.bottom, 32)
        }
        .safeAreaPadding(.bottom, 12)
        .navigationTitle(event.name)
        .navigationBarTitleDisplayMode(.inline)
        .faltamScrollToolbar()
        .background(alignment: .top) { ConfettiView(active: confetti, colors: confettiColors(event)) }
        .sensoryFeedback(.success, trigger: celebrateToken)
        .toolbar {
            ToolbarItemGroup(placement: .topBarTrailing) {
                Button(L10n.edit) { showEditor = true }
                    .accessibilityIdentifier("event.edit")
                Menu {
                    Button(role: .destructive) { confirmDelete = true } label: {
                        Label(L10n.delete, systemImage: "trash")
                    }
                    .accessibilityIdentifier("event.delete")
                } label: {
                    Image(systemName: "ellipsis.circle")
                }
                .accessibilityIdentifier("event.more")
                .accessibilityLabel(L10n.more)
            }
        }
        .confirmationDialog(L10n.deleteConfirm, isPresented: $confirmDelete, titleVisibility: .visible) {
            Button(L10n.delete, role: .destructive) {
                library.delete(id: event.id)
                dismiss()
            }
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

    private var shareButton: some View {
        Button { showShare = true } label: {
            Label(L10n.share, systemImage: "square.and.arrow.up")
                .frame(maxWidth: .infinity)
        }
        .faltamGlassButton(prominent: true)
        .accessibilityIdentifier("share.open")
    }

    private var unitBinding: Binding<DisplayUnit> {
        Binding(get: { library.unit }, set: { library.setUnit($0) })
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
                .faltamGlassButton()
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
        .faltamGlass(in: RoundedRectangle(cornerRadius: 20, style: .continuous))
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
