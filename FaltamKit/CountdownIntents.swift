import AppIntents
import Foundation

public struct CountdownEntity: AppEntity, Identifiable, Sendable {
    public static var typeDisplayRepresentation = TypeDisplayRepresentation(
        name: LocalizedStringResource("intent.event.type", defaultValue: "Evento")
    )
    public static var defaultQuery = CountdownEntityQuery()

    public var id: String
    public var name: String

    public var displayRepresentation: DisplayRepresentation {
        DisplayRepresentation(title: "\(name)")
    }

    public init(id: String, name: String) {
        self.id = id
        self.name = name
    }
}

public struct CountdownEntityQuery: EntityQuery {
    public init() {}

    public func entities(for identifiers: [CountdownEntity.ID]) async throws -> [CountdownEntity] {
        let snapshot = WidgetSnapshot.load()
        return snapshot.events
            .filter { identifiers.contains($0.id.uuidString) }
            .map { CountdownEntity(id: $0.id.uuidString, name: $0.name) }
    }

    public func suggestedEntities() async throws -> [CountdownEntity] {
        WidgetSnapshot.load().events.map { CountdownEntity(id: $0.id.uuidString, name: $0.name) }
    }
}

extension WidgetStyle: AppEnum {
    public static var typeDisplayRepresentation = TypeDisplayRepresentation(
        name: LocalizedStringResource("widget.style.type", defaultValue: "Estilo")
    )

    public static var caseDisplayRepresentations: [WidgetStyle: DisplayRepresentation] {
        [
            .classic: DisplayRepresentation(title: LocalizedStringResource("widget.style.classic", defaultValue: "Clássico")),
            .ring: DisplayRepresentation(title: LocalizedStringResource("widget.style.ring", defaultValue: "Anel")),
            .minimal: DisplayRepresentation(title: LocalizedStringResource("widget.style.minimal", defaultValue: "Mínimo")),
            .photo: DisplayRepresentation(title: LocalizedStringResource("widget.style.photo", defaultValue: "Foto")),
            .bold: DisplayRepresentation(title: LocalizedStringResource("widget.style.bold", defaultValue: "Grande"))
        ]
    }
}

public struct CountdownWidgetIntent: WidgetConfigurationIntent {
    public static var title: LocalizedStringResource = LocalizedStringResource("widget.name", defaultValue: "Contagem")
    public static var description = IntentDescription(
        LocalizedStringResource("widget.description", defaultValue: "Quantos dias faltam para o que importa.")
    )

    @Parameter(title: LocalizedStringResource("widget.config.event", defaultValue: "Evento"))
    public var event: CountdownEntity?

    @Parameter(title: LocalizedStringResource("widget.config.style", defaultValue: "Estilo"))
    public var style: WidgetStyle?

    public init() {}
}

public struct DaysRemainingIntent: AppIntent {
    public static var title: LocalizedStringResource = LocalizedStringResource(
        "intent.days.title",
        defaultValue: "Quantos dias faltam"
    )
    public static var description = IntentDescription(
        LocalizedStringResource(
            "intent.days.detail",
            defaultValue: "Diz quantos dias faltam para um evento."
        )
    )
    public static var openAppWhenRun = false

    @Parameter(title: LocalizedStringResource("intent.event.param", defaultValue: "Evento"))
    public var event: CountdownEntity

    public static var parameterSummary: some ParameterSummary {
        Summary("Quantos dias faltam para \(\.$event)?")
    }

    public init() {}

    public func perform() async throws -> some IntentResult & ProvidesDialog {
        let sentence = CountdownIntentLogic.sentence(forEventID: event.id) ?? L10n.missingEvent
        return .result(dialog: IntentDialog(stringLiteral: sentence))
    }
}

public struct SoonestCountdownIntent: AppIntent {
    public static var title: LocalizedStringResource = LocalizedStringResource(
        "intent.soonest.title",
        defaultValue: "Próxima contagem"
    )
    public static var description = IntentDescription(
        LocalizedStringResource(
            "intent.soonest.detail",
            defaultValue: "Diz quantos dias faltam para o próximo evento."
        )
    )
    public static var openAppWhenRun = false

    public init() {}

    public func perform() async throws -> some IntentResult & ProvidesDialog {
        let sentence = CountdownIntentLogic.soonestSentence() ?? L10n.missingEvent
        return .result(dialog: IntentDialog(stringLiteral: sentence))
    }
}

enum CountdownIntentLogic {
    static func sentence(forEventID id: String) -> String? {
        let snapshot = WidgetSnapshot.load()
        guard let uuid = UUID(uuidString: id),
              let event = snapshot.events.first(where: { $0.id == uuid }) else { return nil }
        return sentence(for: event, snapshot: snapshot)
    }

    static func soonestSentence() -> String? {
        let snapshot = WidgetSnapshot.load()
        guard let model = optionalModel(snapshot) else { return nil }
        return model.presentation.sentence
    }

    private static func sentence(for event: WidgetEvent, snapshot: WidgetSnapshot) -> String {
        let reading = CountdownMath.reading(
            input: event.input,
            isUnlocked: snapshot.isUnlocked,
            now: .now,
            calendar: .current
        )
        return CountdownPresentationBuilder.make(
            reading: reading,
            unit: snapshot.unit,
            name: event.name
        ).sentence
    }

    private static func optionalModel(_ snapshot: WidgetSnapshot) -> CountdownFaceModel? {
        let model = snapshot.model(eventID: nil, requestedStyle: nil, now: .now)
        return model.isEmpty ? nil : model
    }
}
