import PhotosUI
import SwiftUI
import UIKit
import UniformTypeIdentifiers
import RingdayKit

private struct PickedImage: Transferable {
    var data: Data

    static var transferRepresentation: some TransferRepresentation {
        DataRepresentation(importedContentType: .image) { data in
            PickedImage(data: data)
        }
    }
}

struct EventEditorView: View {
    @Environment(CountdownLibrary.self) private var library
    @Environment(EntitlementStore.self) private var entitlements
    @Environment(\.dismiss) private var dismiss
    var eventID: UUID?
    @Binding var paywall: PaywallReason?

    @State private var name = ""
    @State private var kind: EventKind = LaunchFlags.editorKind ?? .countdown
    @State private var date = EventEditorView.initialDate
    @State private var includeTime = false
    @State private var symbolRaw = "emoji:✨"
    @State private var emoji = "✨"
    @State private var paletteID = EventPalette.defaultID
    @State private var recurrence: Recurrence = .none
    @State private var milestones: [Int] = []
    @State private var milestoneDraft = ""
    @State private var checklist: [String] = []
    @State private var checklistDraft = ""
    @State private var photoPath: String?
    @State private var photoItem: PhotosPickerItem?
    @State private var draftID = UUID()
    @State private var confirmDelete = false

    var body: some View {
        Form {
            Section {
                Picker(L10n.kindLabel, selection: $kind) {
                    ForEach(EventKind.allCases) { item in
                        Text(L10n.kindName(item)).tag(item)
                    }
                }
                .pickerStyle(.segmented)
                .accessibilityLabel(L10n.kindLabel)
                .accessibilityIdentifier("event.kind")
                TextField(kind == .countUp ? L10n.countUpNamePlaceholder() : L10n.namePlaceholder, text: $name)
                    .textInputAutocapitalization(kind == .countUp ? .never : .sentences)
                    .accessibilityIdentifier("event.name")
                if kind == .countUp {
                    DatePicker(L10n.startDate, selection: countUpDate, in: ...Date.now, displayedComponents: .date)
                        .accessibilityIdentifier("event.date")
                } else {
                    DatePicker(L10n.date, selection: $date, displayedComponents: includeTime ? [.date, .hourAndMinute] : [.date])
                        .accessibilityIdentifier("event.date")
                    Toggle(L10n.includeTime, isOn: $includeTime)
                        .accessibilityIdentifier("event.time")
                }
            }

            Section(L10n.symbol) {
                TextField(L10n.emoji, text: $emoji)
                    .accessibilityLabel(L10n.emoji)
                    .accessibilityIdentifier("event.emoji")
                    .onChange(of: emoji) { _, value in
                        let trimmed = String(value.prefix(8))
                        if trimmed != value { emoji = trimmed }
                        if !trimmed.isEmpty { symbolRaw = "emoji:\(trimmed)" }
                    }
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 44))], spacing: 8) {
                    ForEach(EventSymbol.emojis, id: \.self) { item in
                        Button(item) {
                            emoji = item
                            symbolRaw = "emoji:\(item)"
                        }
                        .buttonStyle(.plain)
                    }
                }
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 44))], spacing: 8) {
                    ForEach(EventSymbol.symbols, id: \.self) { item in
                        Button {
                            symbolRaw = "sf:\(item)"
                            emoji = ""
                        } label: {
                            Image(systemName: item)
                                .frame(width: 36, height: 36)
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(L10n.symbolName(item))
                        .accessibilityIdentifier("event.symbol.\(item)")
                    }
                }
            }

            Section(L10n.color) {
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 44))], spacing: 10) {
                    ForEach(EventPalette.all) { palette in
                        Button {
                            paletteID = palette.id
                        } label: {
                            Circle()
                                .fill(palette.color)
                                .frame(width: 32, height: 32)
                                .overlay {
                                    if paletteID == palette.id {
                                        Image(systemName: "checkmark")
                                            .font(.caption.bold())
                                            .foregroundStyle(.white)
                                    }
                                }
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(L10n.paletteName(palette.id))
                        .accessibilityIdentifier("palette.\(palette.id)")
                    }
                }
            }

            if kind == .countdown {
                Section(L10n.recurrence) {
                ForEach(Recurrence.allCases) { option in
                    Button {
                        recurrence = option
                    } label: {
                        HStack {
                            Text(L10n.recurrenceName(option))
                            Spacer()
                            if recurrence == option {
                                Image(systemName: "checkmark")
                                    .accessibilityHidden(true)
                            }
                        }
                    }
                    .accessibilityIdentifier("recurrence.\(option.rawValue)")
                }
                }
            }

            Section(L10n.photo) {
                if entitlements.hasAccess {
                    PhotosPicker(selection: $photoItem, matching: .images) {
                        Label(L10n.photoChoose, systemImage: "photo")
                    }
                    .accessibilityIdentifier("event.photo")
                    if photoPath != nil {
                        Button(L10n.photoRemove, role: .destructive) {
                            PhotoStore.remove(relativePath: photoPath)
                            photoPath = nil
                        }
                    }
                } else {
                    Button {
                        paywall = .photo
                    } label: {
                        Label(L10n.photoLocked, systemImage: "lock.fill")
                    }
                    .accessibilityIdentifier("event.photo")
                }
            }

            Section(L10n.milestones) {
                if entitlements.hasAccess {
                    ForEach(milestones, id: \.self) { day in
                        Text(kind == .countUp ? L10n.countUpElapsed(day) : L10n.daysBefore(day))
                    }
                    .onDelete { milestones.remove(atOffsets: $0) }
                    HStack {
                        TextField(kind == .countUp ? L10n.milestonesAfter : L10n.milestonesPlaceholder, text: $milestoneDraft)
                            .keyboardType(.numberPad)
                        Button(L10n.milestonesAdd) { addMilestone() }
                    }
                    .accessibilityIdentifier("milestone.custom")
                } else if kind == .countUp {
                    ForEach(FeatureGate.countUpMilestones, id: \.self) { day in
                        Text(L10n.countUpElapsed(day))
                    }
                    Button {
                        paywall = .milestones
                    } label: {
                        Label(L10n.milestonesLocked, systemImage: "lock.fill")
                    }
                    .accessibilityIdentifier("milestone.custom")
                } else {
                    ForEach(FeatureGate.defaultMilestones, id: \.self) { day in
                        Text(L10n.daysBefore(day))
                    }
                    Button {
                        paywall = .milestones
                    } label: {
                        Label(L10n.milestonesLocked, systemImage: "lock.fill")
                    }
                    .accessibilityIdentifier("milestone.custom")
                }
                if kind == .countUp {
                    Text(L10n.countUpMilestoneNote)
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }

            Section(L10n.checklist) {
                if entitlements.hasAccess {
                    ForEach(checklist, id: \.self) { title in
                        Text(title)
                    }
                    .onDelete { checklist.remove(atOffsets: $0) }
                    HStack {
                        TextField(L10n.checklistPlaceholder, text: $checklistDraft)
                        Button(L10n.checklistAdd) {
                            let trimmed = checklistDraft.trimmingCharacters(in: .whitespacesAndNewlines)
                            guard !trimmed.isEmpty else { return }
                            checklist.append(trimmed)
                            checklistDraft = ""
                        }
                        .accessibilityIdentifier("checklist.add")
                    }
                } else {
                    Button {
                        paywall = .checklist
                    } label: {
                        Label(L10n.checklistLocked, systemImage: "lock.fill")
                    }
                    .accessibilityIdentifier("checklist.add")
                }
            }

            if eventID != nil {
                Section {
                    Button(L10n.delete, role: .destructive) { confirmDelete = true }
                        .accessibilityIdentifier("event.delete")
                }
            }
        }
        .navigationTitle(editorTitle)
        .navigationBarTitleDisplayMode(.inline)
        .ringdayScrollToolbar()
        .toolbar {
            ToolbarItem(placement: .principal) {
                Text(editorTitle)
                    .font(.headline)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                    .accessibilityAddTraits(.isHeader)
            }
            ToolbarItem(placement: .cancellationAction) {
                // The title-string button becomes a bar item and drops its identifier.
                Button(action: { dismiss() }) {
                    Text(L10n.cancel)
                }
                .accessibilityIdentifier("editor.cancel")
                .accessibilityLabel(L10n.cancel)
            }
            ToolbarItem(placement: .confirmationAction) {
                Button(action: save) {
                    Text(L10n.save)
                }
                .accessibilityIdentifier("editor.save")
                .accessibilityLabel(L10n.save)
            }
        }
        .onAppear(perform: load)
        .onChange(of: kind) { _, newKind in
            guard newKind == .countUp else { return }
            let calendar = Calendar.current
            let today = calendar.startOfDay(for: .now)
            date = min(calendar.startOfDay(for: date), today)
            includeTime = false
            recurrence = .none
        }
        .onChange(of: photoItem) { _, item in
            guard let item else { return }
            Task { await loadPhoto(item) }
        }
        .confirmationDialog(L10n.deleteConfirm, isPresented: $confirmDelete, titleVisibility: .visible) {
            Button(L10n.delete, role: .destructive) {
                if let eventID { library.delete(id: eventID) }
                dismiss()
            }
            .accessibilityIdentifier("event.delete.confirm")
        }
    }

    private var editorTitle: String {
        if kind == .countUp {
            return eventID == nil ? L10n.newCountUp : L10n.editCountUp
        }
        return eventID == nil ? L10n.newEvent : L10n.editEvent
    }

    /// New events open 30 days out. `-editorKind countUp` opens on today.
    private static var initialDate: Date {
        if LaunchFlags.editorKind == .countUp {
            return Calendar.current.startOfDay(for: .now)
        }
        return Calendar.current.date(byAdding: .day, value: 30, to: .now) ?? .now
    }

    private var countUpDate: Binding<Date> {
        Binding(
            get: {
                let calendar = Calendar.current
                let today = calendar.startOfDay(for: .now)
                return min(calendar.startOfDay(for: date), today)
            },
            set: { date = $0 }
        )
    }

    private func load() {
        guard let eventID, let event = library.event(id: eventID) else { return }
        name = event.name
        kind = event.kind
        date = event.scheduledDate
        includeTime = event.hasTime && event.kind == .countdown
        symbolRaw = event.symbolRaw
        if case .emoji(let value) = event.symbol { emoji = value }
        paletteID = EventPalette.canonicalID(event.paletteID)
        recurrence = event.recurrence
        milestones = event.milestoneList ?? []
        checklist = event.checklistSorted.map(\.title)
        photoPath = event.photoRelativePath
    }

    private func addMilestone() {
        guard let value = Int(milestoneDraft) else { return }
        milestones = FeatureGate.sanitize(milestones + [value])
        milestoneDraft = ""
    }

    private func save() {
        let draft = EventDraft(
            name: name,
            scheduledDate: date,
            hasTime: kind == .countUp ? false : includeTime,
            symbolRaw: symbolRaw,
            paletteID: paletteID,
            recurrence: kind == .countUp ? .none : recurrence,
            milestones: entitlements.hasAccess ? milestones : nil,
            checklistTitles: entitlements.hasAccess ? checklist : [],
            photoRelativePath: entitlements.hasAccess ? photoPath : nil,
            kind: kind
        )
        let result: SaveResult
        if let eventID {
            result = library.update(eventID, draft: draft)
        } else {
            result = library.create(draft, id: draftID)
        }
        switch result {
        case .saved:
            Task { await NotificationScheduler.authorizeAndSync(library: library) }
            dismiss()
        case .needsUnlock:
            paywall = .limit
        case .invalidName:
            break
        }
    }

    private func loadPhoto(_ item: PhotosPickerItem) async {
        guard entitlements.hasAccess else {
            paywall = .photo
            return
        }
        guard let picked = try? await item.loadTransferable(type: PickedImage.self),
              let image = UIImage(data: picked.data),
              let jpeg = image.jpegData(compressionQuality: 0.82) else { return }
        let id = eventID ?? draftID
        if let path = try? PhotoStore.save(jpeg, id: id) {
            photoPath = path
        }
    }
}
