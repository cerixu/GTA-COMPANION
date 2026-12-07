import SwiftUI
import SwiftData

private enum CompanionTab: String, CaseIterable, Identifiable {
    case overview = "Start"
    case map = "Mapa"
    case checklist = "Lista"
    case guides = "Poradniki"
    case collections = "Kolekcje"
    case fits = "GTA Fits"
    case progress = "Postęp"

    var id: String { rawValue }
    var symbol: String {
        switch self {
        case .overview: "square.grid.2x2"
        case .map: "map"
        case .checklist: "checklist"
        case .guides: "book.closed"
        case .collections: "shippingbox"
        case .fits: "tshirt"
        case .progress: "chart.bar.xaxis"
        }
    }
}

private enum CompanionStyle {
    static let background = Color(red: 0.035, green: 0.045, blue: 0.075)
    static let panel = Color(red: 0.075, green: 0.085, blue: 0.12)
    static let accent = Color(red: 0.30, green: 0.88, blue: 0.92)
    static let muted = Color.white.opacity(0.52)
}

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \ChecklistEntry.createdAt, order: .reverse) private var entries: [ChecklistEntry]
    @State private var selectedTab: CompanionTab = .overview
    @State private var showingEditor = false
    @State private var selectedEntry: ChecklistEntry?
    @State private var searchText = ""
    @State private var selectedFilter = "Wszystkie"

    private let filters = ["Wszystkie", "Do zrobienia", "Ukończone", "Własne"]

    private var completedCount: Int { entries.filter(\.isCompleted).count }
    private var completion: Double { entries.isEmpty ? 0 : Double(completedCount) / Double(entries.count) }
    private var visibleEntries: [ChecklistEntry] {
        entries.filter { entry in
            let matchesSearch = searchText.isEmpty || entry.title.localizedCaseInsensitiveContains(searchText) || entry.category.localizedCaseInsensitiveContains(searchText)
            let matchesFilter: Bool
            switch selectedFilter {
            case "Do zrobienia": matchesFilter = !entry.isCompleted
            case "Ukończone": matchesFilter = entry.isCompleted
            case "Własne": matchesFilter = !entry.isVerified
            default: matchesFilter = true
            }
            return matchesSearch && matchesFilter
        }
    }

    var body: some View {
        ZStack {
            CompanionStyle.background.ignoresSafeArea()
            VStack(spacing: 0) {
                if selectedTab != .map {
                    header.frame(maxWidth: .infinity)
                }
                Group {
                    switch selectedTab {
                    case .overview: overview
                    case .map: InteractiveMapView()
                    case .checklist: checklist
                    case .guides: FieldLibraryView(kind: .guide)
                    case .collections: CollectionHubView()
                    case .fits: GTAFitsView()
                    case .progress: progressView
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .clipped()
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .safeAreaInset(edge: .bottom, spacing: 0) { tabBar }
        }
        .tint(CompanionStyle.accent)
        .task { seedVerifiedChecklistIfNeeded() }
        .sheet(isPresented: $showingEditor) {
            ChecklistEditorView { title, category, notes in
                modelContext.insert(ChecklistEntry(title: title, category: category, notes: notes))
                try? modelContext.save()
            }
            .presentationDetents([.medium, .large])
            .presentationDragIndicator(.visible)
        }
        .sheet(item: $selectedEntry) { entry in
            ChecklistEditorView(entry: entry) { title, category, notes in
                entry.title = title
                entry.category = category
                entry.notes = notes
                try? modelContext.save()
            }
            .presentationDetents([.medium, .large])
            .presentationDragIndicator(.visible)
        }
    }

    @MainActor
    private func seedVerifiedChecklistIfNeeded() {
        let knownIDs = Set(entries.map(\.id))
        let verifiedItems: [(String, String, String, String)] = [
            ("gta6-100-01", "Ukończ główną fabułę", "Fabuła", "Przejdź wszystkie rozdziały i ukończ finał."),
            ("gta6-100-02", "100 zadań opcjonalnych", "Zadania", "Wymagane: 100 zadań opcjonalnych."),
            ("gta6-100-03", "Gang Operations 39/39", "Napady", "Wymagane: 39 z 39."),
            ("gta6-100-04", "Bank Jobs 22/22", "Napady", "Wymagane: 22 z 22."),
            ("gta6-100-05", "Payday Loan Jobs 7/7", "Napady", "Wymagane: 7 z 7."),
            ("gta6-100-06", "Smash 'N' Grabs 34/35", "Napady", "Wymagane: 34 z 35."),
            ("gta6-100-07", "Stick Ups 50/91", "Napady", "Wymagane: 50 z 91."),
            ("gta6-100-08", "Narcotics Fenced $100,000", "Przemyt", "Wymagane: łączna wartość $100,000."),
            ("gta6-100-09", "Jewelry Fenced $100,000", "Przemyt", "Wymagane: łączna wartość $100,000."),
            ("gta6-100-10", "Marked Bills Fenced $250,000", "Przemyt", "Wymagane: łączna wartość $250,000."),
            ("gta6-100-11", "Vaults Hit 8/8", "Napady", "Wymagane: 8 z 8."),
            ("gta6-100-12", "Vehicles Fenced $200,000", "Przemyt", "Wymagane: łączna wartość $200,000."),
            ("gta6-100-13", "Kenton Sets 5/7", "Kolekcje", "Wymagane: 5 z 7. Wszystkie 7 przydaje się do odkryć podwodnych."),
            ("gta6-100-14", "Collectible Card Sets 15/18", "Kolekcje", "Wymagane: 15 pełnych zestawów."),
            ("gta6-100-15", "WAiNK Locations 100", "Odkrywanie", "Wymagane: 100 skanów lokalizacji."),
            ("gta6-100-16", "Underwater Discoveries 33/33", "Kolekcje", "Wymagane: wszystkie 33 odkrycia."),
            ("gta6-100-17", "Magazines, Books & Comics 30/34", "Kolekcje", "Wymagane: 30 z 34 unikalnych pozycji."),
            ("gta6-100-18", "Meditation Spots 15/18", "Aktywności", "Wymagane: 15 z 18 zaliczeń."),
            ("gta6-100-19", "Cocaine Flamingos 100/125", "Kolekcje", "Wymagane: 100 z 125 flamingów."),
            ("gta6-100-20", "Unique Playlists 2/2", "Aktywności", "Wymagane: obie playlisty."),
            ("gta6-100-21", "Discovered Styles 70/79", "Kolekcje", "Wymagane: 70 z 79 stylów."),
            ("gta6-100-22", "Unique Races 30/40", "Aktywności", "Wymagane: 30 wygranych z 40."),
            ("gta6-100-23", "Race Challenge Golds 10/13", "Aktywności", "Wymagane: 10 złotych medali z 13."),
            ("gta6-100-24", "Shooting Range Golds 42/42", "Aktywności", "Wymagane: wszystkie 42 złote medale."),
            ("gta6-100-25", "Video Games 4/4", "Aktywności", "Wymagane: wszystkie 4 gry."),
            ("gta6-100-26", "Pool Opponents 5/7", "Aktywności", "Wymagane: pokonaj 5 z 7 przeciwników."),
            ("gta6-100-27", "Mini Golf 2/3", "Aktywności", "Wymagane: 2 z 3 lokalizacji."),
            ("gta6-100-28", "Basketball Hoops 90/100", "Aktywności", "Wymagane: 90 z 100 koszy."),
            ("gta6-100-29", "Drone Time Trials 42/42", "Aktywności", "Wymagane: wszystkie 42 próby."),
            ("gta6-100-30", "Stunts 300/397", "Aktywności", "Wymagane: 300 z 397 wyczynów."),
            ("gta6-100-31", "Challenges 70/80", "Aktywności", "Wymagane: 70 z 80 wyzwań."),
            ("gta6-100-32", "Bret's Target Decks 15/15", "Aktywności", "Wymagane: wszystkie 15 talii."),
            ("gta6-100-33", "Base Model Vehicles 200/277", "Odkrywanie", "Wymagane: 200 z 277 modeli."),
            ("gta6-100-34", "Standard Issue Weapons 50/66", "Odkrywanie", "Wymagane: 50 z 66 broni."),
            ("gta6-100-35", "Animals Studied 100/255", "Odkrywanie", "Wymagane: 100 z 255 gatunków.")
        ]
        for item in verifiedItems where !knownIDs.contains(item.0) {
            modelContext.insert(ChecklistEntry(id: item.0, title: item.1, category: item.2, isVerified: true, notes: item.3))
        }
        try? modelContext.save()
    }
    private var header: some View {
        HStack {
            Text("GTA VI")
                .font(.system(size: 25, weight: .black, design: .rounded))
                .tracking(1.2)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
                .foregroundStyle(.white)
            Spacer(minLength: 8)
            Text("COMPANION")
                .font(.system(size: 9, weight: .bold, design: .monospaced))
                .tracking(2.0)
                .lineLimit(1)
                .minimumScaleFactor(0.65)
                .foregroundStyle(CompanionStyle.accent)
        }
        .padding(.horizontal, 20)
        .padding(.top, 8)
        .padding(.bottom, 12)
        .frame(maxWidth: .infinity)
    }

    private var overview: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 12) {
                Button { selectedTab = .map } label: {
                    ZStack(alignment: .bottomLeading) {
                        AsyncImage(url: URL(string: "https://www.rockstargames.com/VI/_next/static/media/Jason_Lucia_Rooftop_landscape.0c6p5do~-8~7..jpg?akim=1&imdensity=1&imwidth=3840")) { phase in
                            if let image = phase.image {
                                image.resizable().scaledToFill()
                            } else {
                                LinearGradient(colors: [Color(red: 0.06, green: 0.30, blue: 0.36), Color(red: 0.20, green: 0.10, blue: 0.25)], startPoint: .topLeading, endPoint: .bottomTrailing)
                            }
                        }
                        .frame(height: 190)
                        .clipped()
                        LinearGradient(colors: [.clear, .black.opacity(0.82)], startPoint: .center, endPoint: .bottom)
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("LEONIDA")
                                    .font(.system(size: 9, weight: .bold, design: .monospaced))
                                    .tracking(2.2)
                                    .foregroundStyle(CompanionStyle.accent)
                                Text("MAPA")
                                    .font(.system(size: 25, weight: .black, design: .rounded))
                                    .foregroundStyle(.white)
                            }
                            Spacer()
                            Image(systemName: "arrow.up.right")
                                .font(.system(size: 14, weight: .bold))
                                .foregroundStyle(.white)
                                .frame(width: 38, height: 38)
                                .background(.white.opacity(0.16), in: Circle())
                        }
                        .padding(17)
                    }
                    .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 22).stroke(.white.opacity(0.08), lineWidth: 1))
                }
                .buttonStyle(.plain)

                LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)], spacing: 12) {
                    menuTile("CHECKLISTA", symbol: "checklist", tint: Color(red: 0.08, green: 0.35, blue: 0.39), tab: .checklist)
                    menuTile("PORADNIKI", symbol: "book.closed.fill", tint: Color(red: 0.34, green: 0.18, blue: 0.29), tab: .guides)
                    menuTile("KOLEKCJE", symbol: "shippingbox.fill", tint: Color(red: 0.30, green: 0.25, blue: 0.13), tab: .collections)
                    menuTile("GTA FITS", symbol: "tshirt.fill", tint: Color(red: 0.13, green: 0.25, blue: 0.38), tab: .fits)
                    menuTile("POSTĘP", symbol: "chart.bar.fill", tint: Color(red: 0.25, green: 0.18, blue: 0.37), tab: .progress)
                    menuTile("DODAJ WPIS", symbol: "plus", tint: Color(red: 0.12, green: 0.31, blue: 0.29), tab: .checklist, action: { showingEditor = true })
                }
            }
            .padding(.horizontal, 19)
            .padding(.bottom, 20)
        }
    }

    private func menuTile(_ title: String, symbol: String, tint: Color, tab: CompanionTab, action: (() -> Void)? = nil) -> some View {
        Button {
            if let action { action() } else { selectedTab = tab }
        } label: {
            ZStack(alignment: .bottomLeading) {
                RoundedRectangle(cornerRadius: 19, style: .continuous)
                    .fill(LinearGradient(colors: [tint.opacity(0.95), tint.opacity(0.30), CompanionStyle.panel], startPoint: .topLeading, endPoint: .bottomTrailing))
                Circle()
                    .fill(.white.opacity(0.07))
                    .frame(width: 100, height: 100)
                    .offset(x: 55, y: -30)
                Image(systemName: symbol)
                    .font(.system(size: 27, weight: .light))
                    .foregroundStyle(.white.opacity(0.88))
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)
                    .padding(15)
                HStack {
                    Text(title)
                        .font(.system(size: 11, weight: .black, design: .monospaced))
                        .tracking(1.1)
                        .foregroundStyle(.white)
                    Spacer()
                    Image(systemName: "arrow.up.right")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundStyle(.white.opacity(0.7))
                }
                .padding(14)
            }
            .frame(height: 112)
            .clipShape(RoundedRectangle(cornerRadius: 19, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 19).stroke(.white.opacity(0.07), lineWidth: 1))
        }
        .buttonStyle(.plain)
    }

    private var checklist: some View {
        VStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 12) {
                sectionHeading("CHECKLISTA", trailing: "\(completedCount) / \(entries.count)")
                TextField("Szukaj wpisów…", text: $searchText)
                    .font(.system(size: 14))
                    .padding(12)
                    .background(Color.white.opacity(0.055), in: RoundedRectangle(cornerRadius: 12))
                    .overlay(RoundedRectangle(cornerRadius: 12).stroke(.white.opacity(0.07), lineWidth: 1))
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 7) {
                        ForEach(filters, id: \.self) { filter in
                            Button { selectedFilter = filter } label: {
                                Text(filter).font(.system(size: 11, weight: .semibold))
                                    .foregroundStyle(selectedFilter == filter ? CompanionStyle.background : .white.opacity(0.72))
                                    .padding(.horizontal, 12).padding(.vertical, 8)
                                    .background(selectedFilter == filter ? CompanionStyle.accent : Color.white.opacity(0.07), in: Capsule())
                            }.buttonStyle(.plain)
                        }
                    }
                }
            }
            .padding(.horizontal, 19)
            if visibleEntries.isEmpty {
                Spacer()
                emptyPanel(symbol: "checklist", title: entries.isEmpty ? "Twoja lista jest pusta" : "Brak pasujących wpisów", subtitle: entries.isEmpty ? "Dodaj własne zadanie przyciskiem +. Zweryfikowane elementy gry dodamy po sprawdzeniu źródeł." : "Zmień filtr albo wyszukiwaną frazę.")
                Spacer()
            } else {
                List {
                    ForEach(visibleEntries) { entry in
                        HStack(spacing: 12) {
                            Button {
                                entry.isCompleted.toggle()
                                try? modelContext.save()
                            } label: {
                                Image(systemName: entry.isCompleted ? "checkmark.circle.fill" : "circle")
                                    .font(.system(size: 22))
                                    .foregroundStyle(entry.isCompleted ? CompanionStyle.accent : .white.opacity(0.35))
                            }
                            .buttonStyle(.plain)
                            Button {
                                selectedEntry = entry
                            } label: {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(entry.title)
                                        .font(.system(size: 14, weight: .semibold))
                                        .foregroundStyle(entry.isCompleted ? .white.opacity(0.5) : .white)
                                        .strikethrough(entry.isCompleted)
                                    HStack(spacing: 6) {
                                        Text(entry.category.uppercased())
                                        if !entry.isVerified { Text("WŁASNY WPIS") }
                                    }
                                    .font(.system(size: 9, weight: .bold, design: .monospaced))
                                    .tracking(0.7).foregroundStyle(CompanionStyle.muted)
                                }
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)
                            Spacer()
                        }
                        .listRowBackground(CompanionStyle.panel)
                        .listRowSeparatorTint(.white.opacity(0.06))
                        .swipeActions {
                            Button(role: .destructive) {
                                modelContext.delete(entry)
                                try? modelContext.save()
                            } label: { Label("Usuń", systemImage: "trash") }
                        }
                    }
                }
                .scrollContentBackground(.hidden)
                .listStyle(.plain)
            }
        }
        .padding(.top, 3)
    }

    private var progressView: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                sectionHeading("TWÓJ POSTĘP", trailing: "LOKALNIE")
                VStack(alignment: .leading, spacing: 12) {
                    Text(entries.isEmpty ? "—" : "\(Int(completion * 100))%")
                        .font(.system(size: 42, weight: .bold, design: .rounded)).foregroundStyle(.white)
                    progressTrack
                    Text("\(completedCount) ukończonych z \(entries.count) zapisanych wpisów")
                        .font(.system(size: 12)).foregroundStyle(CompanionStyle.muted)
                }
                .padding(18).background(CompanionStyle.panel, in: RoundedRectangle(cornerRadius: 20))
                HStack(spacing: 10) {
                    statCard(value: "\(completedCount)", label: "UKOŃCZONE", symbol: "checkmark.circle")
                    statCard(value: "\(entries.count - completedCount)", label: "POZOSTAŁE", symbol: "circle")
                }
                sourceNotice
            }
            .padding(19)
        }
    }

    private var progressTrack: some View {
        GeometryReader { proxy in
            ZStack(alignment: .leading) {
                Capsule().fill(Color.white.opacity(0.08))
                Capsule().fill(LinearGradient(colors: [CompanionStyle.accent, Color(red: 0.58, green: 0.48, blue: 0.95)], startPoint: .leading, endPoint: .trailing))
                    .frame(width: proxy.size.width * completion)
            }
        }
        .frame(height: 7)
    }

    private var sourceNotice: some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: "checkmark.shield").foregroundStyle(CompanionStyle.accent)
            VStack(alignment: .leading, spacing: 4) {
                Text("Tylko sprawdzone informacje").font(.system(size: 12, weight: .semibold)).foregroundStyle(.white)
                Text("Nie publikujemy zmyślonych misji, lokacji ani warunków odblokowania.").font(.system(size: 10)).foregroundStyle(CompanionStyle.muted)
            }
        }
        .padding(14).frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.white.opacity(0.035), in: RoundedRectangle(cornerRadius: 15))
    }

    private func placeholder(title: String, subtitle: String, symbol: String) -> some View {
        VStack(spacing: 13) {
            Spacer()
            Image(systemName: symbol).font(.system(size: 31, weight: .light)).foregroundStyle(CompanionStyle.accent)
                .frame(width: 72, height: 72).background(CompanionStyle.accent.opacity(0.09), in: RoundedRectangle(cornerRadius: 22))
            Text(title).font(.system(size: 22, weight: .bold, design: .rounded)).foregroundStyle(.white)
            Text(subtitle).font(.system(size: 13)).foregroundStyle(CompanionStyle.muted).multilineTextAlignment(.center).frame(maxWidth: 290)
            Text("MODUŁ W PRZYGOTOWANIU").font(.system(size: 9, weight: .bold, design: .monospaced)).tracking(1.4).foregroundStyle(CompanionStyle.accent.opacity(0.8)).padding(.top, 5)
            Spacer()
        }.padding(25)
    }

    private var tabBar: some View {
        GeometryReader { proxy in
            HStack(spacing: 0) {
                ForEach(CompanionTab.allCases) { tab in
                    Button { selectedTab = tab } label: {
                        VStack(spacing: 5) {
                            Image(systemName: tab.symbol)
                                .font(.system(size: 17, weight: selectedTab == tab ? .semibold : .regular))
                            Text(tab.rawValue)
                                .font(.system(size: 8, weight: .semibold))
                                .lineLimit(1)
                                .minimumScaleFactor(0.65)
                        }
                        .foregroundStyle(selectedTab == tab ? CompanionStyle.accent : .white.opacity(0.48))
                        .frame(width: proxy.size.width / CGFloat(CompanionTab.allCases.count), height: 54)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
            }
            .frame(width: proxy.size.width, height: 54)
        }
        .frame(height: 54)
        .background(.ultraThinMaterial)
        .overlay(alignment: .top) { Rectangle().fill(.white.opacity(0.08)).frame(height: 0.5) }
        .background(CompanionStyle.background.opacity(0.96).ignoresSafeArea(edges: .bottom))
    }

    private func statCard(value: String, label: String, symbol: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Image(systemName: symbol).font(.system(size: 13)).foregroundStyle(CompanionStyle.accent)
            Text(value).font(.system(size: 22, weight: .bold, design: .rounded).monospacedDigit()).foregroundStyle(.white)
            Text(label).font(.system(size: 8, weight: .bold, design: .monospaced)).tracking(0.7).foregroundStyle(CompanionStyle.muted)
        }
        .frame(maxWidth: .infinity, alignment: .leading).padding(13)
        .background(CompanionStyle.panel, in: RoundedRectangle(cornerRadius: 16))
    }

    private func sectionHeading(_ title: String, trailing: String) -> some View {
        HStack {
            Text(title).font(.system(size: 10, weight: .bold, design: .monospaced)).tracking(1.5).foregroundStyle(.white.opacity(0.78))
            Spacer()
            Text(trailing).font(.system(size: 8, weight: .bold, design: .monospaced)).foregroundStyle(CompanionStyle.accent.opacity(0.85))
        }
    }

    private func quickTile(_ title: String, subtitle: String, symbol: String, tab: CompanionTab) -> some View {
        Button { selectedTab = tab } label: {
            HStack(spacing: 10) {
                Image(systemName: symbol).font(.system(size: 16)).foregroundStyle(CompanionStyle.accent)
                    .frame(width: 36, height: 36).background(CompanionStyle.accent.opacity(0.09), in: RoundedRectangle(cornerRadius: 11))
                VStack(alignment: .leading, spacing: 3) {
                    Text(title).font(.system(size: 12, weight: .semibold)).foregroundStyle(.white)
                    Text(subtitle).font(.system(size: 9)).foregroundStyle(CompanionStyle.muted)
                }
                Spacer(minLength: 0)
            }
            .padding(11).background(CompanionStyle.panel, in: RoundedRectangle(cornerRadius: 15))
        }.buttonStyle(.plain)
    }

    private func emptyPanel(symbol: String, title: String, subtitle: String) -> some View {
        VStack(spacing: 9) {
            Image(systemName: symbol).font(.system(size: 25)).foregroundStyle(CompanionStyle.accent)
            Text(title).font(.system(size: 15, weight: .semibold)).foregroundStyle(.white)
            Text(subtitle).font(.system(size: 11)).foregroundStyle(CompanionStyle.muted).multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity).padding(25).background(CompanionStyle.panel, in: RoundedRectangle(cornerRadius: 19)).padding(.horizontal, 19)
    }
}

private struct ChecklistEditorView: View {
    @Environment(\.dismiss) private var dismiss
    var entry: ChecklistEntry? = nil
    @State private var title = ""
    @State private var category = "Ogólne"
    @State private var notes = ""
    let onSave: (String, String, String) -> Void
    private let categories = ["Ogólne", "Misja", "Znajdźka", "Pojazd", "Ubranie", "Aktywność", "Sekret"]

    var body: some View {
        NavigationStack {
            Form {
                Section(entry == nil ? "Nowy wpis" : "Edytuj wpis") {
                    TextField("Nazwa zadania", text: $title)
                    Picker("Kategoria", selection: $category) {
                        ForEach(categories, id: \.self) { Text($0) }
                    }
                    TextField("Notatki (opcjonalnie)", text: $notes, axis: .vertical).lineLimit(2...5)
                }
                Section {
                    Text("To prywatny wpis użytkownika — zapisany lokalnie na urządzeniu.")
                        .font(.footnote).foregroundStyle(.secondary)
                }
            }
            .navigationTitle(entry == nil ? "Dodaj do checklisty" : "Edytuj checklistę")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Anuluj") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Zapisz") {
                        onSave(title.trimmingCharacters(in: .whitespacesAndNewlines), category, notes)
                        dismiss()
                    }
                    .disabled(title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
            .onAppear {
                guard let entry else { return }
                title = entry.title
                category = entry.category
                notes = entry.notes
            }
        }
    }
}
