import SwiftUI
import SwiftData

private enum CodexCategory: String, CaseIterable, Identifiable {
    case all = "Wszystko"
    case characters = "Postacie"
    case places = "Miejsca"
    case vehicles = "Pojazdy"
    case weapons = "Bronie"
    case style = "Styl"
    case businesses = "Sklepy i usługi"

    var id: String { rawValue }

    var symbol: String {
        switch self {
        case .all: "square.grid.2x2"
        case .characters: "person.2"
        case .places: "map"
        case .vehicles: "car.side"
        case .weapons: "scope"
        case .style: "tshirt"
        case .businesses: "storefront"
        }
    }
}

private struct CodexItem: Identifiable {
    let id: String
    let title: String
    let category: CodexCategory
    let detail: String
    let availability: String
    let sourceTitle: String
    let sourceURL: String

    static let officialRockstar = "https://www.rockstargames.com/VI"
    static let playstation = "https://www.playstation.com/en-us/games/grand-theft-auto-vi/"

    static let catalogue: [CodexItem] = [
        .init(id: "jason-duval", title: "Jason Duval", category: .characters, detail: "Jeden z dwóch głównych bohaterów. Wychował się wśród oszustów i przestępców, a później pracował dla lokalnych przemytników na Keys.", availability: "Potwierdzone przez Rockstar", sourceTitle: "Rockstar Games", sourceURL: officialRockstar),
        .init(id: "lucia-caminos", title: "Lucia Caminos", category: .characters, detail: "Druga główna bohaterka. Po wyjściu z więzienia chce zmienić swoje życie i realizować plan wspólnie z Jasonem.", availability: "Potwierdzone przez Rockstar", sourceTitle: "Rockstar Games", sourceURL: officialRockstar),
        .init(id: "cal-hampton", title: "Cal Hampton", category: .characters, detail: "Przyjaciel Jasona i współpracownik Briana. Lubi obserwować komunikację służb przybrzeżnych i trzymać się z dala od kłopotów.", availability: "Potwierdzone przez Rockstar", sourceTitle: "Rockstar Games", sourceURL: officialRockstar),
        .init(id: "boobie-ike", title: "Boobie Ike", category: .characters, detail: "Lokalna legenda Vice City, której interesy obejmują nieruchomości, klub i studio nagraniowe.", availability: "Potwierdzone przez Rockstar", sourceTitle: "Rockstar Games", sourceURL: officialRockstar),
        .init(id: "real-dimez", title: "Real Dimez", category: .characters, detail: "Duet raperek, który próbuje wrócić na szczyt po wcześniejszym sukcesie i problemach.", availability: "Potwierdzone przez Rockstar", sourceTitle: "Rockstar Games", sourceURL: officialRockstar),
        .init(id: "raul-bautista", title: "Raul Bautista", category: .characters, detail: "Doświadczony złodziej bankowy, który szuka ludzi gotowych podejmować ryzyko.", availability: "Potwierdzone przez Rockstar", sourceTitle: "Rockstar Games", sourceURL: officialRockstar),
        .init(id: "brian-heder", title: "Brian Heder", category: .characters, detail: "Przemytnik działający w rejonie Keys. Udostępnia Jasonowi miejsce do życia w zamian za pomoc przy lokalnych interesach.", availability: "Potwierdzone przez Rockstar", sourceTitle: "Rockstar Games", sourceURL: officialRockstar),

        .init(id: "vice-city", title: "Vice City", category: .places, detail: "Główne miasto znane z neonowego nocnego życia i nadmorskiego klimatu. Jest częścią stanu Leonida.", availability: "Potwierdzona lokacja", sourceTitle: "Rockstar Games", sourceURL: officialRockstar),
        .init(id: "port-gellhorn", title: "Port Gellhorn", category: .places, detail: "Jedna z prezentowanych przez Rockstar destynacji w Leonidzie.", availability: "Potwierdzona lokacja", sourceTitle: "Rockstar Games", sourceURL: officialRockstar),
        .init(id: "ambrosia", title: "Ambrosia", category: .places, detail: "Jedna z oficjalnie prezentowanych destynacji w stanie Leonida.", availability: "Potwierdzona lokacja", sourceTitle: "Rockstar Games", sourceURL: officialRockstar),
        .init(id: "mount-kalaga", title: "Mount Kalaga", category: .places, detail: "Region prezentowany przez Rockstar. Oficjalne materiały pokazują go jako jeden z obszarów Leonidy.", availability: "Potwierdzona lokacja", sourceTitle: "Rockstar Games", sourceURL: officialRockstar),

        .init(id: "grotti-cheetah-95", title: "’95 Grotti Cheetah", category: .vehicles, detail: "Sportowy samochód w stylu połowy lat 90. Wymieniony w materiałach dotyczących edycji Ultimate.", availability: "Bonus / zawartość edycji Ultimate", sourceTitle: "PlayStation", sourceURL: playstation),
        .init(id: "dinka-enduro", title: "Dinka Enduro", category: .vehicles, detail: "Motocykl należący do pojazdów safehouse Jasona.", availability: "Potwierdzony pojazd", sourceTitle: "PlayStation", sourceURL: playstation),
        .init(id: "crest-kayak", title: "Crest Kayak", category: .vehicles, detail: "Kajak wymieniony wśród pojazdów dostępnych przy kryjówce Jasona.", availability: "Potwierdzony pojazd", sourceTitle: "PlayStation", sourceURL: playstation),
        .init(id: "shitzu-squalo", title: "Shitzu Squalo", category: .vehicles, detail: "Łódź motorowa prezentowana w materiałach edycji Ultimate.", availability: "Bonus / zawartość edycji Ultimate", sourceTitle: "PlayStation", sourceURL: playstation),
        .init(id: "vapid-dominator-buggy", title: "’67 Vapid Dominator Buggy", category: .vehicles, detail: "Pojazd terenowy powiązany z Mud Club i garażem Paradise Garage w Watson Bay.", availability: "Bonus / zawartość edycji Ultimate", sourceTitle: "PlayStation", sourceURL: playstation),
        .init(id: "vapid-ganado-retro", title: "Vapid Ganado Retro Build", category: .vehicles, detail: "Specjalna modyfikacja klasycznego pickupa Jasona.", availability: "Bonus / zawartość edycji Ultimate", sourceTitle: "PlayStation", sourceURL: playstation),
        .init(id: "vapid-stanier-55", title: "’55 Vapid Stanier Sedan", category: .vehicles, detail: "Klasyczny sedan wymieniony w materiałach sklepu Rockstar dotyczących edycji i bonusów.", availability: "Wymieniony w materiałach Rockstar; szczegóły do weryfikacji w grze", sourceTitle: "Rockstar Store", sourceURL: "https://store.rockstargames.com/game/buy-gta-vi"),

        .init(id: "morgan-revolvers", title: "Hawk & Little Morgan Revolvers", category: .weapons, detail: "Para spersonalizowanych rewolwerów w stylistyce Vice City, opisana w materiałach edycji Ultimate.", availability: "Bonus / zawartość edycji Ultimate", sourceTitle: "PlayStation", sourceURL: playstation),
        .init(id: "girardi-es9", title: "Girardi ES9 Jasona", category: .weapons, detail: "Pistolet Jasona wymieniony wśród broni z personalizowanymi wariantami.", availability: "Potwierdzona broń", sourceTitle: "PlayStation", sourceURL: playstation),
        .init(id: "klose-k17", title: "Klose K17 Lucii", category: .weapons, detail: "Pistolet Lucii wymieniony wśród broni z personalizowanymi wariantami.", availability: "Potwierdzona broń", sourceTitle: "PlayStation", sourceURL: playstation),

        .init(id: "vice-city-style", title: "Vice City Style", category: .style, detail: "Zestaw stylizacji obejmujący ubrania, fryzury, tatuaże i inne elementy wyglądu Jasona i Lucii.", availability: "Zawartość edycji / bonus", sourceTitle: "PlayStation", sourceURL: playstation),
        .init(id: "goodtime-gear", title: "Goodtime Gear", category: .style, detail: "Kolekcja ubrań i akcesoriów inspirowana fikcyjnym programem telewizyjnym Goodtime State.", availability: "Potwierdzona kolekcja", sourceTitle: "PlayStation", sourceURL: playstation),

        .init(id: "rideout-customs", title: "Rideout Customs", category: .businesses, detail: "Warsztat oferujący rozbudowane modyfikacje pojazdów. W materiałach PlayStation oznaczony jako dostępny wyłącznie w edycji Ultimate.", availability: "Wyłącznie edycja Ultimate według materiałów PlayStation", sourceTitle: "PlayStation", sourceURL: playstation),
        .init(id: "sara-salon", title: "Sara’s Unisex Salon", category: .businesses, detail: "Salon z fryzurami dla Jasona i Lucii, a także usługami zarostu, makijażu i paznokci. Wskazany jako zawartość Ultimate.", availability: "Wyłącznie edycja Ultimate według materiałów PlayStation", sourceTitle: "PlayStation", sourceURL: playstation),
        .init(id: "stock-305", title: "Stock 305", category: .businesses, detail: "Sklep odzieżowy z unikalnymi stylizacjami dla Jasona i Lucii. Wskazany jako zawartość Ultimate.", availability: "Wyłącznie edycja Ultimate według materiałów PlayStation", sourceTitle: "PlayStation", sourceURL: playstation),
        .init(id: "electric-fang", title: "Electric Fang Tattoo", category: .businesses, detail: "Salon tatuażu z kolekcją ponad 50 wzorów opisanych w materiałach edycji Ultimate.", availability: "Wyłącznie edycja Ultimate według materiałów PlayStation", sourceTitle: "PlayStation", sourceURL: playstation),
        .init(id: "one-eyed-willies", title: "One-Eyed Willie’s", category: .businesses, detail: "Warsztat specjalizujący się w modyfikacjach terenowych i ręcznie malowanych projektach. Wskazany jako zawartość Ultimate.", availability: "Wyłącznie edycja Ultimate według materiałów PlayStation", sourceTitle: "PlayStation", sourceURL: playstation)
    ]
}

private enum CodexStyle {
    static let background = Color(red: 0.035, green: 0.045, blue: 0.075)
    static let panel = Color(red: 0.075, green: 0.085, blue: 0.12)
    static let accent = Color(red: 0.30, green: 0.88, blue: 0.92)
    static let muted = Color.white.opacity(0.52)
}

struct CodexView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \FieldRecord.createdAt, order: .reverse) private var savedRecords: [FieldRecord]
    @State private var search = ""
    @State private var category: CodexCategory = .all
    @State private var showingGuides = false

    private var trackedRecords: [FieldRecord] {
        savedRecords.filter { $0.kind == "Katalog GTA VI" }
    }

    private var completedIDs: Set<String> {
        Set(trackedRecords.filter(\.isCompleted).map(\.id))
    }

    private var filteredItems: [CodexItem] {
        CodexItem.catalogue.filter { item in
            let categoryMatch = category == .all || item.category == category
            let queryMatch = search.isEmpty ||
                item.title.localizedCaseInsensitiveContains(search) ||
                item.detail.localizedCaseInsensitiveContains(search) ||
                item.category.rawValue.localizedCaseInsensitiveContains(search) ||
                item.availability.localizedCaseInsensitiveContains(search)
            return categoryMatch && queryMatch
        }
    }

    private var completedCount: Int { trackedRecords.filter(\.isCompleted).count }

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 16) {
                    hero
                    searchField
                    categoryPicker
                    HStack {
                        Text("\(filteredItems.count) ELEMENTÓW W KATALOGU")
                        Spacer()
                        Text("\(completedCount) / \(CodexItem.catalogue.count) ODHACZONYCH")
                            .foregroundStyle(CodexStyle.accent)
                    }
                    .font(.system(size: 8, weight: .bold, design: .monospaced))
                    .tracking(0.8)
                    .foregroundStyle(CodexStyle.muted)

                    if filteredItems.isEmpty {
                        emptyState
                    } else {
                        LazyVStack(spacing: 9) {
                            ForEach(filteredItems) { item in
                                itemCard(item)
                            }
                        }
                    }

                    guideShortcut
                    sourceFooter
                }
                .padding(.horizontal, 17)
                .padding(.top, 5)
                .padding(.bottom, 24)
            }
            .background(CodexStyle.background)
            .navigationBarHidden(true)
            .sheet(isPresented: $showingGuides) {
                NavigationStack {
                    FieldLibraryView(kind: .guide)
                        .toolbar {
                            ToolbarItem(placement: .topBarTrailing) {
                                Button("Gotowe") { showingGuides = false }
                            }
                        }
                }
                .preferredColorScheme(.dark)
            }
        }
        .tint(CodexStyle.accent)
    }

    private var hero: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Label("LEONIDA DATABASE", systemImage: "square.stack.3d.up")
                    .font(.system(size: 9, weight: .bold, design: .monospaced))
                    .tracking(1.3)
                    .foregroundStyle(CodexStyle.accent)
                Spacer()
                Text("WERSJA 1.0")
                    .font(.system(size: 8, weight: .bold, design: .monospaced))
                    .foregroundStyle(CodexStyle.muted)
            }
            Text("Wszystko o GTA VI.")
                .font(.system(size: 25, weight: .black, design: .rounded))
                .foregroundStyle(.white)
            Text("Jedna wyszukiwarka dla postaci, miejsc, pojazdów, broni, stylu i usług. Każdy wpis ma źródło, a Twój postęp zapisuje się na iPhonie.")
                .font(.system(size: 11))
                .foregroundStyle(CodexStyle.muted)
                .fixedSize(horizontal: false, vertical: true)
            HStack(spacing: 7) {
                metric("\(CodexItem.catalogue.count)", "WPISÓW")
                metric("\(CodexCategory.allCases.count - 1)", "KATEGORII")
                metric("\(completedCount)", "ODHACZONE")
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            LinearGradient(colors: [Color(red: 0.08, green: 0.25, blue: 0.31), CodexStyle.panel, CodexStyle.panel], startPoint: .topLeading, endPoint: .bottomTrailing),
            in: RoundedRectangle(cornerRadius: 19, style: .continuous)
        )
        .overlay(RoundedRectangle(cornerRadius: 19).stroke(.white.opacity(0.07), lineWidth: 1))
    }

    private func metric(_ value: String, _ label: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(value).font(.system(size: 17, weight: .bold, design: .rounded)).foregroundStyle(.white)
            Text(label).font(.system(size: 7, weight: .bold, design: .monospaced)).tracking(0.7).foregroundStyle(CodexStyle.muted)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(9)
        .background(.black.opacity(0.16), in: RoundedRectangle(cornerRadius: 10))
    }

    private var searchField: some View {
        HStack(spacing: 9) {
            Image(systemName: "magnifyingglass").foregroundStyle(CodexStyle.accent)
            TextField("Szukaj wszystkiego w GTA VI…", text: $search)
                .font(.system(size: 13))
                .foregroundStyle(.white)
                .autocorrectionDisabled()
        }
        .padding(13)
        .background(CodexStyle.panel, in: RoundedRectangle(cornerRadius: 12))
        .overlay(RoundedRectangle(cornerRadius: 12).stroke(.white.opacity(0.06), lineWidth: 1))
    }

    private var categoryPicker: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 7) {
                ForEach(CodexCategory.allCases) { item in
                    Button { category = item } label: {
                        Label(item.rawValue, systemImage: item.symbol)
                            .font(.system(size: 10, weight: .semibold))
                            .foregroundStyle(category == item ? CodexStyle.background : .white.opacity(0.75))
                            .padding(.horizontal, 11)
                            .padding(.vertical, 9)
                            .background(category == item ? CodexStyle.accent : CodexStyle.panel, in: Capsule())
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private func itemCard(_ item: CodexItem) -> some View {
        let recordID = "codex-\(item.id)"
        let isCompleted = completedIDs.contains(recordID)

        return VStack(alignment: .leading, spacing: 9) {
            HStack(alignment: .top, spacing: 10) {
                Button { toggle(item, recordID: recordID) } label: {
                    Image(systemName: isCompleted ? "checkmark.circle.fill" : "circle")
                        .font(.system(size: 22))
                        .foregroundStyle(isCompleted ? CodexStyle.accent : .white.opacity(0.35))
                }
                .buttonStyle(.plain)
                VStack(alignment: .leading, spacing: 4) {
                    Text(item.title)
                        .font(.system(size: 14, weight: .bold))
                        .foregroundStyle(.white)
                    HStack(spacing: 6) {
                        Text(item.category.rawValue.uppercased())
                        Text("•")
                        Text(item.availability.uppercased())
                            .lineLimit(2)
                    }
                    .font(.system(size: 7, weight: .bold, design: .monospaced))
                    .tracking(0.35)
                    .foregroundStyle(CodexStyle.accent.opacity(0.9))
                }
                Spacer(minLength: 0)
            }
            Text(item.detail)
                .font(.system(size: 11))
                .foregroundStyle(CodexStyle.muted)
                .fixedSize(horizontal: false, vertical: true)
            if let url = URL(string: item.sourceURL) {
                Link(destination: url) {
                    Label("Źródło: \(item.sourceTitle)", systemImage: "arrow.up.right")
                        .font(.system(size: 9, weight: .semibold))
                        .foregroundStyle(CodexStyle.accent)
                }
            }
        }
        .padding(13)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(CodexStyle.panel, in: RoundedRectangle(cornerRadius: 15))
        .overlay(RoundedRectangle(cornerRadius: 15).stroke(.white.opacity(0.05), lineWidth: 1))
        .opacity(isCompleted ? 0.72 : 1)
    }

    private var emptyState: some View {
        VStack(spacing: 8) {
            Image(systemName: "magnifyingglass").font(.system(size: 25)).foregroundStyle(CodexStyle.accent)
            Text("Nic tu nie znaleziono").font(.system(size: 14, weight: .semibold)).foregroundStyle(.white)
            Text("Zmień kategorię albo wpisz inną frazę.")
                .font(.system(size: 10)).foregroundStyle(CodexStyle.muted)
        }
        .frame(maxWidth: .infinity)
        .padding(25)
        .background(CodexStyle.panel, in: RoundedRectangle(cornerRadius: 15))
    }

    private var guideShortcut: some View {
        Button { showingGuides = true } label: {
            HStack(spacing: 11) {
                Image(systemName: "book.closed.fill")
                    .font(.system(size: 17))
                    .foregroundStyle(CodexStyle.accent)
                    .frame(width: 38, height: 38)
                    .background(CodexStyle.accent.opacity(0.09), in: RoundedRectangle(cornerRadius: 11))
                VStack(alignment: .leading, spacing: 3) {
                    Text("MOJE PORADNIKI I NOTATKI")
                        .font(.system(size: 10, weight: .bold, design: .monospaced))
                        .foregroundStyle(.white)
                    Text("Własne instrukcje, strategie i zapiski offline")
                        .font(.system(size: 9))
                        .foregroundStyle(CodexStyle.muted)
                }
                Spacer()
                Image(systemName: "chevron.right").font(.system(size: 10, weight: .bold)).foregroundStyle(CodexStyle.muted)
            }
            .padding(12)
            .background(CodexStyle.panel, in: RoundedRectangle(cornerRadius: 14))
        }
        .buttonStyle(.plain)
    }

    private var sourceFooter: some View {
        VStack(alignment: .leading, spacing: 5) {
            Label("WERYFIKACJA ŹRÓDEŁ", systemImage: "checkmark.shield")
                .font(.system(size: 9, weight: .bold, design: .monospaced))
                .foregroundStyle(CodexStyle.accent)
            Text("To pierwszy pakiet wpisów opartych na materiałach Rockstar Games i PlayStation. Bonusy edycji Ultimate są oznaczone osobno. Katalog nie udaje jeszcze kompletnej listy wszystkich elementów gry.")
                .font(.system(size: 9))
                .foregroundStyle(CodexStyle.muted)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(13)
        .background(.white.opacity(0.035), in: RoundedRectangle(cornerRadius: 13))
    }

    private func toggle(_ item: CodexItem, recordID: String) {
        if let existing = trackedRecords.first(where: { $0.id == recordID }) {
            existing.isCompleted.toggle()
        } else {
            let record = FieldRecord(
                id: recordID,
                kind: "Katalog GTA VI",
                title: item.title,
                subtitle: item.category.rawValue,
                notes: item.detail + "\nŹródło: " + item.sourceURL,
                isCompleted: true
            )
            modelContext.insert(record)
        }
        try? modelContext.save()
    }
}
