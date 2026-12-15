import SwiftUI
import SwiftData

private enum LeonidaChronicleStyle {
    static let background = Color(red: 0.035, green: 0.045, blue: 0.075)
    static let panel = Color(red: 0.075, green: 0.085, blue: 0.12)
    static let raised = Color(red: 0.105, green: 0.12, blue: 0.16)
    static let accent = Color(red: 0.30, green: 0.88, blue: 0.92)
    static let pink = Color(red: 0.96, green: 0.43, blue: 0.68)
    static let gold = Color(red: 0.95, green: 0.72, blue: 0.34)
    static let green = Color(red: 0.38, green: 0.82, blue: 0.58)
    static let muted = Color.white.opacity(0.55)
}

private struct ChronicleTask: Identifiable {
    let id: String
    let title: String
    let detail: String
    let note: String?

    init(_ id: String, _ title: String, _ detail: String, note: String? = nil) {
        self.id = id
        self.title = title
        self.detail = detail
        self.note = note
    }
}

private struct ChronicleSource: Identifiable {
    let title: String
    let url: String
    var id: String { url }
}

private struct ChronicleChapter: Identifiable {
    let number: Int
    let title: String
    let setting: String
    let mood: String
    let pointOfNoReturn: String
    let warning: String
    let missables: [ChronicleTask]
    let experiences: [ChronicleTask]
    let sources: [ChronicleSource]

    var id: Int { number }
    var allTasks: [ChronicleTask] { missables + experiences }
}

private enum LeonidaChronicleData {
    static let chapters: [ChronicleChapter] = [
        ChronicleChapter(
            number: 1,
            title: "Just Like Paradise",
            setting: "Leonida Keys • Key Lento",
            mood: "Zwolnij, poznaj Keys i urządź życie Jasona, zanim historia ruszy dalej.",
            pointOfNoReturn: "Recalibration",
            warning: "Najbezpieczniej potraktuj Recalibration jako granicę. Część poradników wskazuje Tourist Trap, ale Recalibration pojawia się wcześniej i rozpoczyna serię misji bez swobodnego powrotu do domu. Zrób osobny zapis przed rozpoczęciem.",
            missables: [
                ChronicleTask("chronicle-c1-cash", "Zabezpiecz pieniądze w BuckMe", "Przenieś co najmniej $5,000 do Family Savings. Gotówka przy postaci i środki na zwykłym koncie nie przechodzą bezpiecznie przez koniec rozdziału. Family Savings zostaje, ale wpłaconych tam pieniędzy nie da się wypłacić."),
                ChronicleTask("chronicle-c1-donnie-gun", "Rewolwer H&L .38 Donniego", "W misji Don Gone zajrzyj do bagażnika samochodu Donniego i zabierz broń, zanim pozbędziesz się auta."),
                ChronicleTask("chronicle-c1-balcony", "Medytacja z Lucią na balkonie", "Po Down to Earth porozmawiaj z Lucią w domu i pójdź za nią na balkon. Ta konkretna sesja jest dostępna tylko tutaj. Wymóg trofeum jest opisywany różnie, ale pominięcie nie blokuje 100% znajdziek."),
                ChronicleTask("chronicle-c1-shirley", "Dwa zlecenia Shirley", "Zrób Get Shirley's Rum, a następnie Steal the Scooter. Drugie zlecenie zależy od pierwszego; oba znikają po zamknięciu swobodnej eksploracji rozdziału."),
                ChronicleTask("chronicle-c1-home-reading", "Przeszukaj dom Jasona", "Zanim stracisz dostęp do domu w Key Lento, sprawdź pomieszczenia i zabierz leżące tam magazyny oraz książki. Nie zostawiaj tego na później, bo domu nie odzyskasz."),
                ChronicleTask("chronicle-c1-railing", "Napraw poręcz przy domu Jasona", "Wykonaj drobne prace przy domu, w tym naprawę poręczy. To zadanie jest związane z pierwszą kryjówką i znika wraz z utratą domu po zakończeniu rozdziału."),
                ChronicleTask("chronicle-c1-cigars", "Cygaro Macizo Mandy", "W Pipework sprawdź podwórko Mandy. Podnoszony przedmiot łatwo przeoczyć, gdy skupisz się na celu misji."),
                ChronicleTask("chronicle-c1-donnie-shades", "Okulary lotnicze Donniego", "Podczas Don Gone sprawdź półkę w łazience przyczepy Donniego. Zapisz okulary w garderobie, jeśli chcesz zachować ten wariant wyglądu."),
                ChronicleTask("chronicle-c1-necklace", "Naszyjnik dla Lucii", "Po Feng Shui kup naszyjnik w The Siren's Chest za $475. Jeżeli później trafi do Lindy z powodu zaległego czynszu, odzyskasz go przez opłacenie należności w recepcji motelu."),
                ChronicleTask("chronicle-c1-yacht-glasses", "Okulary dla Lucii na jachcie", "Podczas Day Release porozmawiaj z parą przy schodach na środkowym pokładzie. To dodatkowa kosmetyczna rzecz, nie cel główny misji.", note: "Dodatkowy kosmetyczny missable z poradników społecznościowych."),
                ChronicleTask("chronicle-c1-andy-jacket", "Kurtka Andy dla Lucii", "To nie jest przygotowanie przed Recalibration. W końcowym ciągu fabularnym, podczas Home Sweet Home, zadzwoń po podwózkę od Andy i dotrzyj do jej auta niezauważenie. Nagroda jest związana z alternatywną stylizacją.", note: "Warunek skradania opisany przez poradniki społecznościowe. Zrób tę czynność, gdy misja da ci taką możliwość."),
                ChronicleTask("chronicle-c1-rusty-anchor", "Koszulka i czapka Rusty Anchor", "Na początku Swamped po wiadomości od Cala odwiedź Rusty Anchor, rozpocznij Ring the Bell!, a po odwiezieniu Cala do domu kup koszulkę i czapkę w barze.", note: "Opcjonalna aktywność i kosmetyczne nagrody."),
                ChronicleTask("chronicle-c1-lost-drugs", "Find the Lost Drugs", "Po Buck Me sprawdź zlecenie dotyczące czterech zgubionych paczek w Mariana County. Zrób je przed końcem rozdziału, jeżeli chcesz domknąć wszystkie lokalne zadania.", note: "Zadanie opcjonalne, pominięcie nie blokuje 100% gry.")
            ],
            experiences: [
                ChronicleTask("chronicle-c1-explore", "Poznaj Leonida Keys bez pośpiechu", "Zrób kilka objazdów po wyspach, bocznych drogach i nabrzeżach. Ten rozdział najlepiej działa jako spokojne poznawanie świata, a nie sprint od znacznika do znacznika."),
                ChronicleTask("chronicle-c1-dive", "Poznaj nurkowanie Kentona", "Gdy pojawi się dostęp do nurkowania, odwiedź miejsca Kentona i sprawdź podwodne skarby. Nie musisz czyścić ich wszystkich teraz: poradniki wskazują, że skarby Kentona wracają później w fabule."),
                ChronicleTask("chronicle-c1-fishing", "Wybierz się na ryby z Calem", "Po odblokowaniu wędkarstwa zrób wyzwanie Cala. To dobra odmiana od misji i sposób na poznanie przyrody Keys. Nie jest to aktywność, którą musisz wymaksować przed końcem rozdziału: wędkarstwo wraca później."),
                ChronicleTask("chronicle-c1-cop-scanner", "Odblokuj skaner policyjny", "Ukończ Unwanted Attention. Cop Scanner przydaje się do nasłuchiwania komunikatów służb i lepszego poznawania świata."),
                ChronicleTask("chronicle-c1-neighborhood", "Obchodź Key Lento i szukaj spotkań", "Nie ograniczaj się do ikon misji. Zwracaj uwagę na wyprzedaże garażowe, krzyki mieszkańców i spotkania Strangers and Freaks. Focus mode pomaga namierzyć postacie, których nie widać od razu."),
                ChronicleTask("chronicle-c1-skunk", "Poznaj Skunk Apeology 101", "Ta seria zaczyna się już w pierwszym rozdziale, ale nie jest ograniczona do niego. Sprawdź ją, gdy trafisz na trop, lecz nie przerywaj przez nią ważniejszych przygotowań."),
                ChronicleTask("chronicle-c1-animals", "Obserwuj zwierzęta i odwiedzaj przyrodę", "Do Progress → Animals zapisują się badane gatunki. Przytrzymaj celowanie, a potem użyj przycisku obserwacji. Możesz też głaskać psy i koty; to daje krótkie wzmocnienie Focus."),
                ChronicleTask("chronicle-c1-headwear", "Zapisuj zdobyte czapki i okulary w garderobie", "Łup z pokonanych przeciwników może zawierać nakrycia głowy i okulary. Odkładaj je do garderoby, zamiast trzymać na sobie: po śmierci albo wyjściu z gry niezapisane elementy mogą przepaść."),
                ChronicleTask("chronicle-c1-fences", "Poznaj paserów i system kradzionych aut", "Sprawdź, co przyjmują Donnie i Brian, i naucz się rozpoznawać pojazdy warte odstawienia. To przygotuje cię do zarabiania w kolejnych rozdziałach."),
                ChronicleTask("chronicle-c1-home-life", "Wykorzystaj dom Jasona", "Sprawdź garderobę, wyposażenie, trening i dostępne drobne prace przy domu. To ostatni etap, w którym ta kryjówka jest twoją bazą.")
            ],
            sources: [
                ChronicleSource(title: "GTA Dojo • Rozdział 1 i missables", url: "https://gtadojo.com/guides/chapter-1-walkthrough-and-missables"),
                ChronicleSource(title: "GTA Dojo • Przed końcem rozdziału 1", url: "https://gtadojo.com/guides/before-finishing-chapter-1"),
                ChronicleSource(title: "Nexzy • Dodatkowe przedmioty i stroje", url: "https://www.nexzyapp.com/games/grand-theft-auto-vi/guide/gta-6-chapter-1-guide")
            ]
        ),
        ChronicleChapter(
            number: 2,
            title: "Paradise Lost",
            setting: "Port Gellhorn • Starlet Motel",
            mood: "Zbieraj rzeczy z motelu, rozkręć handel samochodami i przygotuj kapitał na Vice City.",
            pointOfNoReturn: "Checking Out",
            warning: "Checking Out pojawia się po ukończeniu pozostałych głównych misji i zgromadzeniu $15,000. Gdy rozpoczniesz tę misję, Starlet Motel przestanie być twoją bazą. Pieniądze i zarejestrowane samochody przechodzą dalej.",
            missables: [
                ChronicleTask("chronicle-c2-vicki-card", "Karta Vicki", "Leży na podłodze w łazience biura motelu, obok toalety. Zabierz ją przed Checking Out."),
                ChronicleTask("chronicle-c2-victor-card", "Karta Victora Maravilli", "Znajduje się na lodówce we wspólnej kuchni Starlet Motel."),
                ChronicleTask("chronicle-c2-necklace", "Odzyskaj naszyjnik Lucii, jeśli ma go Linda", "Jeżeli Jason kupił naszyjnik w rozdziale 1, ale zalega z czynszem, Linda może go zatrzymać. Opłać należność przy recepcji przed wyprowadzką."),
                ChronicleTask("chronicle-c2-save", "Zapis przed Checking Out", "Zapisz grę w osobnym slocie przed wejściem do pokoju i rozpoczęciem misji. To jedyny wygodny powrót do stanu sprzed utraty motelu.")
            ],
            experiences: [
                ChronicleTask("chronicle-c2-moses", "Wykorzystaj darmową rejestrację u Mosesa", "Pierwsza rejestracja samochodu jest darmowa. Wybierz pojazd, który naprawdę chcesz zachować na dalszą część gry."),
                ChronicleTask("chronicle-c2-sidejobs", "Zrób opcjonalne roboty w Port Gellhorn", "Sprawdź Pick Up a Gun, Hit Avery Pawn, Hit Kingpin Bowling i Impounded Vehicle. To dobry sposób na poznanie różnych aktywności, zanim przeniesiesz się do Vice City."),
                ChronicleTask("chronicle-c2-farm", "Zacznij zlecenia na farmie McKittrick", "Sprawdź ulotkę Pilot Wanted przed biurem motelu. Prowadzi do Check Out McKittrick Farm."),
                ChronicleTask("chronicle-c2-cars", "Poznaj obrót kradzionymi samochodami", "Przetestuj sprzedaż aut u Mosesa i korzystaj z bagażnika Dunka jako punktu zrzutu. Dochód pomoże uzbierać wymagane $15,000."),
                ChronicleTask("chronicle-c2-billy", "Sprawdź aktywności Billy'ego", "Zrób Thrillbillies i Twist Wrist, Smash, Grab, jeśli lubisz dodatkowe jazdy. Poradniki różnie klasyfikują je jako główne lub poboczne; jeżeli Checking Out nie pojawi się po pozostałych misjach i zebraniu $15,000, wykonaj oba zadania i sprawdź dziennik ponownie.")
            ],
            sources: [
                ChronicleSource(title: "GTA Dojo • Rozdział 2 i missables", url: "https://gtadojo.com/guides/chapter-2-walkthrough-and-missables"),
                ChronicleSource(title: "GTA Dojo • Wszystkie missables", url: "https://gtadojo.com/guides/all-missables")
            ]
        ),
        ChronicleChapter(
            number: 3,
            title: "Tits, Ass, Drug Money",
            setting: "Vice City • Bayside",
            mood: "Najbardziej otwarty etap: rozbuduj kontakty, narzędzia do napadów i własną flotę.",
            pointOfNoReturn: "The Cartel Heist",
            warning: "Nie rozpoczynaj finałowego skoku, dopóki nie sprawdzisz mieszkania w Bayside, laptopa, wyścigu Yago i przedmiotów ukrytych w misjach. Po skoku i przeprowadzce do Ocean Beach tracisz dostęp do mieszkania.",
            missables: [
                ChronicleTask("chronicle-c3-monty", "Pistolet Monty's 1922", "W The Missing Link wróć do pomieszczenia po obezwładnieniu Monty'ego i podnieś broń z podłogi przed zakończeniem misji."),
                ChronicleTask("chronicle-c3-kalinga", "Kalinga .50 Gila i $1,500", "W Safe Word zaakceptuj trening otwierania sejfu i otwórz go. Broń oraz gotówka przepadają, gdy misja się zakończy."),
                ChronicleTask("chronicle-c3-bag", "Torba Boobiego z $3,500", "W Bricked Up zabierz czerwoną torbę ze skrytką w kryjówce narkotykowej."),
                ChronicleTask("chronicle-c3-watch", "Zegarek Crowex Octane od Halifaxa", "W Dubious Provenance przekaż Halifaxowi statuę i zaakceptuj zegarek. Odrzucenie wymiany zamyka tę okazję."),
                ChronicleTask("chronicle-c3-growler", "Growler Vanessy i garaż Del Rio Boulevard", "W mieszkaniu Bayside odblokuj laptop i przejdź wskazówki. To źródło auta oraz dostępu do darmowego garażu."),
                ChronicleTask("chronicle-c3-magazines", "Dwa magazyny w mieszkaniu Bayside", "Zabierz Passion B.C. z okolicy wanny oraz Two Pricks in the Bush ze stolika w salonie, zanim opuścisz mieszkanie."),
                ChronicleTask("chronicle-c3-yago", "Wyścig Race Against Yago", "Gdy Yago zadzwoni, przyjmij wyścig. To aktywność na czas; okazja przepada po wygaśnięciu wezwania."),
                ChronicleTask("chronicle-c3-save", "Zapis przed The Cartel Heist", "Zrób osobny zapis przed rozpoczęciem skoku. Nie ma ponownego uruchamiania ukończonych misji.")
            ],
            experiences: [
                ChronicleTask("chronicle-c3-tools", "Najpierw odblokuj kontakty i narzędzia", "Car Service odblokowuje Randy'ego, Boobie Time otwiera sklep Yasmani, Credit Check daje jammer do oznaczonych banknotów, a Steal the Zorrusso dla Randy'ego odblokowuje kloner kluczy i listę życzeń aut."),
                ChronicleTask("chronicle-c3-snapgun", "Zdobądź snap gun od Yasmani", "Zrób pierwsze zlecenie jubilerskie Yasmani. Narzędzie rozszerza możliwości kolejnych skoków."),
                ChronicleTask("chronicle-c3-yasmani", "Przetestuj napady na sejfy i banki", "Po odblokowaniu narzędzi sprawdź sejfy, małe banki i oznaczone pieniądze. Wcześniejsze przygotowanie zwiększa wygodę późniejszych skoków."),
                ChronicleTask("chronicle-c3-randy", "Rozkręć listę samochodów Randy'ego", "Wykorzystaj listę życzeń i kloner kluczy, aby szukać konkretnych aut zamiast kręcić się bez celu."),
                ChronicleTask("chronicle-c3-get-wheels", "Zrób opcjonalne Get Your Wheels", "To dodatkowa aktywność rozdziału. Warto ją zaliczyć, zanim przejdziesz do finałowego skoku.")
            ],
            sources: [
                ChronicleSource(title: "GTA Dojo • Rozdział 3 i missables", url: "https://gtadojo.com/guides/chapter-3-walkthrough-and-missables"),
                ChronicleSource(title: "GTA Dojo • Wszystkie missables", url: "https://gtadojo.com/guides/all-missables")
            ]
        ),
        ChronicleChapter(
            number: 4,
            title: "Vice City, Baby",
            setting: "Vice City • Y Hotel",
            mood: "Zbuduj plan skoku, wykorzystaj wolny czas po robocie i przygotuj ekwipunek na długi ciąg misji.",
            pointOfNoReturn: "Sunset • notatka w recepcji Y Hotel",
            warning: "Po zabraniu notatki w Y Hotel fabuła przechodzi w serię misji bez swobodnego powrotu aż do Operation Savage Glory w rozdziale 5. Konto bieżące zostanie zamrożone. Przed tym momentem zadbaj o gotówkę przy postaci, amunicję, pancerz i odpowiedni zapas na opłatę Abe'a w następnym rozdziale.",
            missables: [
                ChronicleTask("chronicle-c4-bad-driver", "Bad Driver! z Felipe", "Zadanie otwiera się po Party Hard, ale znika po rozpoczęciu Power Play. Wybór przy Felipe ma różne konsekwencje: zabicie daje $20,000, oszczędzenie może dać jego samochód później. Nie ma jednej obowiązkowej odpowiedzi."),
                ChronicleTask("chronicle-c4-lmg", "LMG-6 Francisco", "W VCIA Takedown podnieś broń z podłogi po ostatniej walce, zanim wejdziesz do vana. Po zakończeniu misji okazja znika."),
                ChronicleTask("chronicle-c4-date", "It's a Date!", "Zrób opcjonalne zadanie przed przejściem do Sunset. Misje poboczne potrafią wypadać z mapy wraz z postępem fabuły."),
                ChronicleTask("chronicle-c4-save", "Zapis przed Sunset", "Po VCIA Takedown zapisz grę w osobnym slocie, zanim wrócisz do Y Hotel i zabierzesz notatkę z recepcji."),
                ChronicleTask("chronicle-c4-money", "Przygotuj środki przed zamrożeniem konta", "Nie przenoś wszystkiego do Family Savings. Zostaw $150,000 na koncie bieżącym na opłatę Abe'a w rozdziale 5, a oprócz tego przygotuj gotówkę do wydania podczas odcinka bez dostępu do banku.")
            ],
            experiences: [
                ChronicleTask("chronicle-c4-preps", "Zrób wszystkie przygotowania do VCIA Takedown", "Misja pojawia się po zadaniach przygotowawczych oraz Headliners. Wykonanie całego zestawu pozwala wejść w finał z pełnym planem i większą kontrolą nad przebiegiem akcji."),
                ChronicleTask("chronicle-c4-vault", "Otwórz pierwszy skarbiec z Yasmani", "Po VCIA Takedown Yasmani może zlecić That's Where the Money Is…. Pełny łup to około $80,000 w oznaczonych banknotach, a potem odblokowują się wskazówki dotyczące furgonetek ochrony."),
                ChronicleTask("chronicle-c4-party", "Zajrzyj na imprezę Eddiego Acosty", "Rooftop party to dodatkowa scena i aktywność. Samo zapłacenie Eddiemu nie daje potwierdzonej korzyści, więc nie wydawaj pieniędzy tylko z grzeczności."),
                ChronicleTask("chronicle-c4-felipe-choice", "Przemyśl wybór przy Felipe", "Zdecyduj, czy ważniejsza jest natychmiastowa gotówka, czy możliwość zdobycia auta później. To ciekawy przykład, gdzie warto zachować osobny zapis przed decyzją."),
                ChronicleTask("chronicle-c4-gear", "Przygotuj wyposażenie na długi ciąg misji", "Przed Sunset kup amunicję, ulepsz broń, uzupełnij pancerz i leczenie oraz wybierz stroje, których chcesz używać. W czasie blokady nie licz na swobodne zakupy.")
            ],
            sources: [
                ChronicleSource(title: "GTA Dojo • Rozdział 4 i przygotowanie do rozdziału 5", url: "https://gtadojo.com/guides/chapter-4-walkthrough-and-missables"),
                ChronicleSource(title: "GTA Dojo • Wszystkie missables", url: "https://gtadojo.com/guides/all-missables"),
                ChronicleSource(title: "GTA Dojo • Rozdział 5 i opłata Abe'a", url: "https://gtadojo.com/guides/chapter-5-walkthrough")
            ]
        ),
        ChronicleChapter(
            number: 5,
            title: "Top of the World, Ma",
            setting: "Vice City • Pegassi Residences",
            mood: "Domknij główny wątek, odblokuj ostatnią kryjówkę, a potem wróć do Leonidy po swoje 100%.",
            pointOfNoReturn: "Protective Custody • spotkanie z Abe'em",
            warning: "Po spotkaniu z Abe'em zaczynają się dwie ostatnie misje. Po napisach gra przywraca swobodną rozgrywkę tuż przed tym spotkaniem, więc nadal można wrócić do świata i dokończyć aktywności. Osobny zapis nadal jest rozsądny, jeśli chcesz sprawdzić różne zakończenia.",
            missables: [
                ChronicleTask("chronicle-c5-save", "Zapis przed Protective Custody", "Zrób osobny zapis przed ponownym spotkaniem z Abe'em. To ostatni próg przed finałem i dobry punkt do zachowania wariantów zakończenia."),
                ChronicleTask("chronicle-c5-fee", "Zostaw $150,000 na koncie bieżącym", "Po Honest Abe wykonaj Pay Abe's Fee przez BuckMe. Pieniądze muszą być na koncie bieżącym, nie w Family Savings, bo oszczędności nie da się wypłacić."),
                ChronicleTask("chronicle-c5-prep", "Wykorzystaj czas po Operation Savage Glory", "Po tej misji wraca swobodna eksploracja. Zanim zapłacisz Abe'owi i rozpoczniesz finał, przygotuj wyposażenie i zapisz stan gry.")
            ],
            experiences: [
                ChronicleTask("chronicle-c5-penthouse", "Obejrzyj nowy penthouse i garaż", "Operation Savage Glory daje $50,000 oraz penthouse w Pegassi Residences z garażem. Sprawdź nową bazę, garderobę i możliwości przechowywania aut."),
                ChronicleTask("chronicle-c5-free-roam", "Wróć do aktywności, które odkładałeś", "Większość znajdziek, aktywności i zadań pobocznych pozostaje dostępna po napisach. Nie musisz czyścić całej mapy przed finałem."),
                ChronicleTask("chronicle-c5-endings", "Zachowaj zapis przed wyborem finału", "Gra przywraca cię przed spotkanie z Abe'em po zakończeniu historii. Osobny slot pozwala testować inne decyzje bez utraty dotychczasowego przebiegu."),
                ChronicleTask("chronicle-c5-100", "Zrób końcowy obchód Leonidy", "Po fabule wróć do mapy, brakujących znajdziek, wyścigów, aktywności i kolekcji. Korzystaj z filtrów warstw zamiast szukać wszystkiego naraz.")
            ],
            sources: [
                ChronicleSource(title: "GTA Dojo • Rozdział 5 i finał", url: "https://gtadojo.com/guides/chapter-5-walkthrough"),
                ChronicleSource(title: "GTA Dojo • Wszystkie missables", url: "https://gtadojo.com/guides/all-missables")
            ]
        )
    ]
}

struct ChapterGuideView: View {
    @Query(sort: \FieldRecord.createdAt, order: .reverse) private var savedRecords: [FieldRecord]

    private let recordKind = "Kronika Leonidy"

    private func completedCount(for chapter: ChronicleChapter) -> Int {
        let ids = Set(chapter.allTasks.map(\.id))
        return savedRecords.filter { $0.kind == recordKind && ids.contains($0.id) && $0.isCompleted }.count
    }

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 16) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("KRONIKA LEONIDY")
                            .font(.system(size: 10, weight: .black, design: .monospaced))
                            .tracking(2.2)
                            .foregroundStyle(LeonidaChronicleStyle.accent)
                        Text("Zanim ruszysz dalej.")
                            .font(.system(size: 29, weight: .black, design: .rounded))
                            .foregroundStyle(.white)
                        Text("Rzeczy do zabezpieczenia, okazje ograniczone fabułą i aktywności, dzięki którym każdy rozdział daje coś więcej niż samą listę misji.")
                            .font(.system(size: 12))
                            .foregroundStyle(LeonidaChronicleStyle.muted)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .padding(.top, 5)

                    HStack(spacing: 10) {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .foregroundStyle(LeonidaChronicleStyle.gold)
                        VStack(alignment: .leading, spacing: 3) {
                            Text("Zasada bezpieczeństwa")
                                .font(.system(size: 12, weight: .bold))
                                .foregroundStyle(.white)
                            Text("Przed każdą misją oznaczoną jako punkt bez powrotu zrób ręczny zapis w nowym slocie. Gra nie pozwala swobodnie powtarzać ukończonych misji.")
                                .font(.system(size: 10))
                                .foregroundStyle(LeonidaChronicleStyle.muted)
                        }
                    }
                    .padding(13)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(LeonidaChronicleStyle.gold.opacity(0.09), in: RoundedRectangle(cornerRadius: 16))
                    .overlay(RoundedRectangle(cornerRadius: 16).stroke(LeonidaChronicleStyle.gold.opacity(0.18), lineWidth: 1))

                    ForEach(LeonidaChronicleData.chapters) { chapter in
                        NavigationLink {
                            ChronicleChapterDetailView(chapter: chapter)
                        } label: {
                            chapterCard(chapter)
                        }
                        .buttonStyle(.plain)
                    }

                    Text("Informacje o missables są rozdzielone od swobodnych aktywności. Pozycje opisywane tylko przez pojedyncze poradniki mają dodatkową adnotację, zamiast udawać pewnik.")
                        .font(.system(size: 10))
                        .foregroundStyle(LeonidaChronicleStyle.muted)
                        .padding(.top, 3)
                }
                .padding(.horizontal, 18)
                .padding(.top, 8)
                .padding(.bottom, 24)
            }
            .background(LeonidaChronicleStyle.background)
            .toolbar(.hidden, for: .navigationBar)
        }
        .tint(LeonidaChronicleStyle.accent)
    }

    private func chapterCard(_ chapter: ChronicleChapter) -> some View {
        let completed = completedCount(for: chapter)
        let total = chapter.allTasks.count
        let ratio = total == 0 ? 0 : Double(completed) / Double(total)

        return VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top, spacing: 12) {
                VStack(alignment: .leading, spacing: 5) {
                    Text("ROZDZIAŁ 0\(chapter.number)")
                        .font(.system(size: 9, weight: .black, design: .monospaced))
                        .tracking(1.3)
                        .foregroundStyle(LeonidaChronicleStyle.accent)
                    Text(chapter.title)
                        .font(.system(size: 19, weight: .black, design: .rounded))
                        .foregroundStyle(.white)
                    Text(chapter.setting.uppercased())
                        .font(.system(size: 8, weight: .bold, design: .monospaced))
                        .tracking(0.7)
                        .foregroundStyle(LeonidaChronicleStyle.muted)
                }
                Spacer()
                Image(systemName: "arrow.up.right")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundStyle(.white.opacity(0.75))
                    .frame(width: 34, height: 34)
                    .background(.white.opacity(0.07), in: Circle())
            }
            Text(chapter.mood)
                .font(.system(size: 11))
                .foregroundStyle(.white.opacity(0.78))
                .fixedSize(horizontal: false, vertical: true)
            HStack(spacing: 7) {
                Image(systemName: "lock.fill")
                    .font(.system(size: 9))
                Text("GRANICA: \(chapter.pointOfNoReturn)")
                    .font(.system(size: 8, weight: .black, design: .monospaced))
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)
                Spacer(minLength: 4)
                Text("\(completed)/\(total)")
                    .font(.system(size: 9, weight: .bold, design: .monospaced))
                    .monospacedDigit()
            }
            .foregroundStyle(LeonidaChronicleStyle.gold)
            GeometryReader { proxy in
                ZStack(alignment: .leading) {
                    Capsule().fill(.white.opacity(0.07))
                    Capsule().fill(LeonidaChronicleStyle.accent)
                        .frame(width: proxy.size.width * ratio)
                }
            }
            .frame(height: 4)
        }
        .padding(15)
        .background(
            LinearGradient(
                colors: [LeonidaChronicleStyle.raised, LeonidaChronicleStyle.panel],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            ),
            in: RoundedRectangle(cornerRadius: 19, style: .continuous)
        )
        .overlay(RoundedRectangle(cornerRadius: 19).stroke(.white.opacity(0.07), lineWidth: 1))
    }
}

private struct ChronicleChapterDetailView: View {
    let chapter: ChronicleChapter
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \FieldRecord.createdAt, order: .reverse) private var savedRecords: [FieldRecord]
    @Environment(\.openURL) private var openURL

    private let recordKind = "Kronika Leonidy"

    private var completedIDs: Set<String> {
        Set(savedRecords.filter { $0.kind == recordKind && $0.isCompleted }.map(\.id))
    }

    private var completedCount: Int {
        chapter.allTasks.filter { completedIDs.contains($0.id) }.count
    }

    private func toggle(_ task: ChronicleTask) {
        if let record = savedRecords.first(where: { $0.kind == recordKind && $0.id == task.id }) {
            record.isCompleted.toggle()
        } else {
            modelContext.insert(FieldRecord(
                id: task.id,
                kind: recordKind,
                title: task.title,
                subtitle: "Rozdział \(chapter.number) • \(chapter.title)",
                notes: task.detail,
                isCompleted: true
            ))
        }
        try? modelContext.save()
    }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 17) {
                VStack(alignment: .leading, spacing: 7) {
                    Text("KRONIKA • ROZDZIAŁ 0\(chapter.number)")
                        .font(.system(size: 9, weight: .black, design: .monospaced))
                        .tracking(1.6)
                        .foregroundStyle(LeonidaChronicleStyle.accent)
                    Text(chapter.title)
                        .font(.system(size: 28, weight: .black, design: .rounded))
                        .foregroundStyle(.white)
                    Text(chapter.setting)
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(LeonidaChronicleStyle.muted)
                    Text("\(completedCount) z \(chapter.allTasks.count) odhaczonych")
                        .font(.system(size: 10, weight: .bold, design: .monospaced))
                        .foregroundStyle(LeonidaChronicleStyle.green)
                }
                .padding(.top, 8)

                VStack(alignment: .leading, spacing: 8) {
                    Label("PUNKT BEZ POWROTU", systemImage: "lock.fill")
                        .font(.system(size: 9, weight: .black, design: .monospaced))
                        .tracking(1)
                        .foregroundStyle(LeonidaChronicleStyle.gold)
                    Text(chapter.pointOfNoReturn)
                        .font(.system(size: 19, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)
                    Text(chapter.warning)
                        .font(.system(size: 11))
                        .foregroundStyle(.white.opacity(0.78))
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(15)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(LeonidaChronicleStyle.gold.opacity(0.09), in: RoundedRectangle(cornerRadius: 17))
                .overlay(RoundedRectangle(cornerRadius: 17).stroke(LeonidaChronicleStyle.gold.opacity(0.18), lineWidth: 1))

                taskSection(
                    title: "ZABIERZ, ZANIM ZNIKNIE",
                    subtitle: "Rzeczy, które mogą przepaść wraz z misją, domem albo zamknięciem rozdziału. Część odbierzesz dopiero podczas końcowego ciągu misji, więc czytaj warunek przy każdym wpisie.",
                    tasks: chapter.missables,
                    tint: LeonidaChronicleStyle.pink
                )

                taskSection(
                    title: "WYCIŚNIJ TEN ROZDZIAŁ",
                    subtitle: "Aktywności i odblokowania, które nadają temu etapowi więcej smaku.",
                    tasks: chapter.experiences,
                    tint: LeonidaChronicleStyle.accent
                )

                VStack(alignment: .leading, spacing: 10) {
                    Text("ŹRÓDŁA I WERYFIKACJA")
                        .font(.system(size: 9, weight: .black, design: .monospaced))
                        .tracking(1.1)
                        .foregroundStyle(LeonidaChronicleStyle.muted)
                    ForEach(chapter.sources) { source in
                        Button {
                            if let url = URL(string: source.url) { openURL(url) }
                        } label: {
                            HStack(spacing: 9) {
                                Image(systemName: "arrow.up.right.square")
                                    .foregroundStyle(LeonidaChronicleStyle.accent)
                                Text(source.title)
                                    .font(.system(size: 11, weight: .semibold))
                                    .foregroundStyle(.white)
                                    .multilineTextAlignment(.leading)
                                Spacer()
                            }
                            .padding(11)
                            .background(LeonidaChronicleStyle.panel, in: RoundedRectangle(cornerRadius: 12))
                        }
                        .buttonStyle(.plain)
                    }
                    Text("Poradniki fanowskie nie są oficjalnymi materiałami Rockstar. Gdy źródła się różnią, aplikacja wskazuje bezpieczniejszy moment albo opisuje niepewność wprost.")
                        .font(.system(size: 9))
                        .foregroundStyle(LeonidaChronicleStyle.muted)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(.top, 2)
            }
            .padding(.horizontal, 17)
            .padding(.bottom, 28)
        }
        .background(LeonidaChronicleStyle.background)
        .toolbar {
            ToolbarItem(placement: .principal) {
                Text("KRONIKA LEONIDY")
                    .font(.system(size: 10, weight: .black, design: .monospaced))
                    .tracking(1.2)
                    .foregroundStyle(LeonidaChronicleStyle.accent)
            }
        }
        .toolbarBackground(LeonidaChronicleStyle.background, for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
    }

    private func taskSection(title: String, subtitle: String, tasks: [ChronicleTask], tint: Color) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.system(size: 12, weight: .black, design: .monospaced))
                    .tracking(0.7)
                    .foregroundStyle(tint)
                Text(subtitle)
                    .font(.system(size: 10))
                    .foregroundStyle(LeonidaChronicleStyle.muted)
                    .fixedSize(horizontal: false, vertical: true)
            }
            ForEach(tasks) { task in
                taskRow(task, tint: tint)
            }
        }
    }

    private func taskRow(_ task: ChronicleTask, tint: Color) -> some View {
        let isDone = completedIDs.contains(task.id)

        return HStack(alignment: .top, spacing: 10) {
            Button {
                toggle(task)
            } label: {
                Image(systemName: isDone ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 21, weight: .regular))
                    .foregroundStyle(isDone ? LeonidaChronicleStyle.green : .white.opacity(0.34))
                    .padding(.top, 1)
            }
            .buttonStyle(.plain)
            .accessibilityLabel(isDone ? "Oznacz jako nieukończone" : "Oznacz jako ukończone")

            VStack(alignment: .leading, spacing: 5) {
                Text(task.title)
                    .font(.system(size: 12, weight: .bold))
                    .foregroundStyle(isDone ? .white.opacity(0.48) : .white)
                    .strikethrough(isDone)
                Text(task.detail)
                    .font(.system(size: 10))
                    .foregroundStyle(LeonidaChronicleStyle.muted)
                    .fixedSize(horizontal: false, vertical: true)
                if let note = task.note {
                    Text(note)
                        .font(.system(size: 9, weight: .semibold))
                        .foregroundStyle(LeonidaChronicleStyle.gold)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            Spacer(minLength: 0)
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(LeonidaChronicleStyle.panel, in: RoundedRectangle(cornerRadius: 14))
        .overlay(alignment: .leading) {
            RoundedRectangle(cornerRadius: 2).fill(tint.opacity(0.75)).frame(width: 3).padding(.vertical, 11)
        }
    }
}
