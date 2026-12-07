import SwiftUI
import SwiftData

enum FieldRecordKind: String {
    case location = "Lokacja"
    case guide = "Poradnik"
    case collection = "Kolekcja"

    var title: String {
        switch self {
        case .location: "Mapa / lokacje"
        case .guide: "Poradniki"
        case .collection: "Kolekcje"
        }
    }

    var symbol: String {
        switch self {
        case .location: "mappin.and.ellipse"
        case .guide: "book.closed"
        case .collection: "shippingbox"
        }
    }

    var addTitle: String {
        switch self {
        case .location: "Dodaj lokację"
        case .guide: "Dodaj poradnik"
        case .collection: "Dodaj przedmiot"
        }
    }

    var titleHint: String {
        switch self {
        case .location: "Nazwa miejsca"
        case .guide: "Tytuł poradnika"
        case .collection: "Nazwa przedmiotu"
        }
    }

    var subtitleHint: String {
        switch self {
        case .location: "Obszar, adres lub współrzędne"
        case .guide: "Kategoria / etap gry"
        case .collection: "Typ, zestaw lub kategoria"
        }
    }

    var notesHint: String {
        switch self {
        case .location: "Opis miejsca, wskazówki dojazdu, co znaleźć…"
        case .guide: "Instrukcja krok po kroku, wymagania, uwagi…"
        case .collection: "Wymagania, miejsce zdobycia, dodatkowe informacje…"
        }
    }

    var completionLabel: String {
        switch self {
        case .location: "Odwiedzone"
        case .guide: "Ukończone"
        case .collection: "Zdobyte"
        }
    }
}

private enum FieldLibraryStyle {
    static let panel = Color(red: 0.075, green: 0.085, blue: 0.12)
    static let accent = Color(red: 0.30, green: 0.88, blue: 0.92)
    static let muted = Color.white.opacity(0.52)
}

struct FieldLibraryView: View {
    let kind: FieldRecordKind
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \FieldRecord.createdAt, order: .reverse) private var allRecords: [FieldRecord]
    @State private var search = ""
    @State private var showingEditor = false
    @State private var selectedRecord: FieldRecord?

    private var records: [FieldRecord] {
        allRecords.filter {
            $0.kind == kind.rawValue &&
            (search.isEmpty || $0.title.localizedCaseInsensitiveContains(search) ||
             $0.subtitle.localizedCaseInsensitiveContains(search) ||
             $0.notes.localizedCaseInsensitiveContains(search))
        }
    }

    private var completedCount: Int { records.filter(\.isCompleted).count }

    var body: some View {
        VStack(spacing: 13) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("OFFLINE FIELD DATABASE")
                        .font(.system(size: 9, weight: .bold, design: .monospaced))
                        .tracking(1.5).foregroundStyle(FieldLibraryStyle.accent)
                    Text(kind.title)
                        .font(.system(size: 23, weight: .black, design: .rounded))
                        .foregroundStyle(.white)
                }
                Spacer()
                Button { showingEditor = true } label: {
                    Image(systemName: "plus").font(.system(size: 15, weight: .bold))
                        .foregroundStyle(.black).frame(width: 42, height: 42)
                        .background(FieldLibraryStyle.accent, in: Circle())
                }
                .accessibilityLabel(kind.addTitle)
            }
            .padding(.horizontal, 19)

            HStack(spacing: 8) {
                Image(systemName: "magnifyingglass").foregroundStyle(FieldLibraryStyle.muted)
                TextField("Szukaj w zapisanych wpisach…", text: $search)
                    .font(.system(size: 13)).foregroundStyle(.white)
            }
            .padding(12)
            .background(FieldLibraryStyle.panel, in: RoundedRectangle(cornerRadius: 13))
            .padding(.horizontal, 19)

            HStack {
                Label("\(records.count) wpisów", systemImage: kind.symbol)
                Spacer()
                Text("\(completedCount) / \(records.count) • \(kind.completionLabel.uppercased())")
            }
            .font(.system(size: 9, weight: .bold, design: .monospaced))
            .foregroundStyle(FieldLibraryStyle.muted)
            .padding(.horizontal, 20)

            if records.isEmpty {
                Spacer()
                VStack(spacing: 11) {
                    Image(systemName: kind.symbol).font(.system(size: 30, weight: .light))
                        .foregroundStyle(FieldLibraryStyle.accent)
                    Text("Brak zapisanych wpisów")
                        .font(.system(size: 16, weight: .semibold)).foregroundStyle(.white)
                    Text("Dodaj własne dane. Wszystko zostanie zapisane na tym iPhonie i będzie dostępne offline.")
                        .font(.system(size: 11)).foregroundStyle(FieldLibraryStyle.muted)
                        .multilineTextAlignment(.center)
                    Button(kind.addTitle) { showingEditor = true }
                        .font(.system(size: 12, weight: .bold)).foregroundStyle(.black)
                        .padding(.horizontal, 16).padding(.vertical, 10)
                        .background(FieldLibraryStyle.accent, in: Capsule())
                }
                .padding(24).frame(maxWidth: .infinity)
                .background(FieldLibraryStyle.panel, in: RoundedRectangle(cornerRadius: 19))
                .padding(.horizontal, 19)
                Spacer()
            } else {
                List {
                    ForEach(records) { record in
                        HStack(spacing: 11) {
                            Button {
                                record.isCompleted.toggle()
                                try? modelContext.save()
                            } label: {
                                Image(systemName: record.isCompleted ? "checkmark.circle.fill" : "circle")
                                    .font(.system(size: 21))
                                    .foregroundStyle(record.isCompleted ? FieldLibraryStyle.accent : .white.opacity(0.35))
                            }
                            .buttonStyle(.plain)
                            VStack(alignment: .leading, spacing: 4) {
                                Text(record.title)
                                    .font(.system(size: 13, weight: .semibold))
                                    .foregroundStyle(record.isCompleted ? .white.opacity(0.5) : .white)
                                    .strikethrough(record.isCompleted)
                                if !record.subtitle.isEmpty {
                                    Text(record.subtitle)
                                        .font(.system(size: 10)).foregroundStyle(FieldLibraryStyle.muted)
                                        .lineLimit(2)
                                }
                            }
                            Spacer(minLength: 4)
                            Button { selectedRecord = record } label: {
                                Image(systemName: "chevron.right")
                                    .font(.system(size: 10, weight: .bold))
                                    .foregroundStyle(FieldLibraryStyle.muted)
                                    .padding(8)
                            }
                            .buttonStyle(.plain)
                        }
                        .listRowBackground(FieldLibraryStyle.panel)
                        .listRowSeparatorTint(.white.opacity(0.06))
                        .swipeActions {
                            Button(role: .destructive) {
                                modelContext.delete(record)
                                try? modelContext.save()
                            } label: { Label("Usuń", systemImage: "trash") }
                        }
                    }
                }
                .scrollContentBackground(.hidden)
                .listStyle(.plain)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .padding(.top, 4)
        .sheet(isPresented: $showingEditor) {
            FieldRecordEditor(kind: kind) { record in
                modelContext.insert(record)
                try? modelContext.save()
            }
        }
        .sheet(item: $selectedRecord) { record in
            FieldRecordEditor(kind: kind, record: record) { _ in
                try? modelContext.save()
            }
        }
    }
}

private struct FieldRecordEditor: View {
    let kind: FieldRecordKind
    var record: FieldRecord?
    let onSave: (FieldRecord) -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var title = ""
    @State private var subtitle = ""
    @State private var notes = ""
    @State private var isCompleted = false

    var body: some View {
        NavigationStack {
            Form {
                Section("Informacje") {
                    TextField(kind.titleHint, text: $title)
                    TextField(kind.subtitleHint, text: $subtitle)
                }
                Section("Notatki") {
                    TextField(kind.notesHint, text: $notes, axis: .vertical)
                        .lineLimit(4...9)
                }
                if record != nil {
                    Section {
                        Toggle(kind.completionLabel, isOn: $isCompleted)
                    }
                }
                Section {
                    Label("Prywatny wpis zapisany lokalnie. Nie wymaga internetu.", systemImage: "iphone")
                        .font(.footnote).foregroundStyle(.secondary)
                }
            }
            .navigationTitle(record == nil ? kind.addTitle : "Edytuj wpis")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Anuluj") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Zapisz") {
                        let target = record ?? FieldRecord(kind: kind.rawValue, title: title)
                        target.title = title.trimmingCharacters(in: .whitespacesAndNewlines)
                        target.subtitle = subtitle
                        target.notes = notes
                        target.isCompleted = isCompleted
                        onSave(target)
                        dismiss()
                    }
                    .disabled(title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
            .onAppear {
                guard let record else { return }
                title = record.title
                subtitle = record.subtitle
                notes = record.notes
                isCompleted = record.isCompleted
            }
        }
    }
}
