import SwiftUI
import SwiftData

private enum CompanionTab: String, CaseIterable, Identifiable {
    case overview = "Start"
    case map = "Mapa"
    case checklist = "Lista"
    case guides = "Poradniki"
    case collections = "Kolekcje"

    var id: String { rawValue }

    var symbol: String {
        switch self {
        case .overview: "square.grid.2x2"
        case .map: "map"
        case .checklist: "checklist"
        case .guides: "book.closed"
        case .collections: "shippingbox"
        }
    }
}

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \ChecklistEntry.title) private var entries: [ChecklistEntry]
    @State private var selectedTab: CompanionTab = .overview

    private let accent = Color(red: 0.30, green: 0.88, blue: 0.92)
    private let background = Color(red: 0.035, green: 0.045, blue: 0.075)

    var body: some View {
        ZStack {
            background.ignoresSafeArea()

            VStack(spacing: 0) {
                header

                Group {
                    switch selectedTab {
                    case .overview: overview
                    case .map: emptyState(title: "Mapa Leonidy", subtitle: "Warstwa mapy pojawi się po zebraniu i weryfikacji danych lokalizacji.", symbol: "map")
                    case .checklist: checklist
                    case .guides: emptyState(title: "Poradniki", subtitle: "Instrukcje będą oznaczone rozdziałem, spoilerami i źródłami.", symbol: "book.closed")
                    case .collections: emptyState(title: "Kolekcje", subtitle: "Ubrania, fryzury, zegarki, pojazdy i znajdźki — bez fikcyjnych wpisów.", symbol: "shippingbox")
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)

                tabBar
            }
        }
        .tint(accent)
    }

    private var header: some View {
        HStack(alignment: .center) {
            VStack(alignment: .leading, spacing: 4) {
                Text("LEONIDA / FIELD GUIDE")
                    .font(.system(size: 10, weight: .bold, design: .monospaced))
                    .tracking(2.2)
                    .foregroundStyle(accent)
                Text("GTA COMPANION")
                    .font(.system(size: 23, weight: .black, design: .rounded))
                    .tracking(-0.7)
            }
            Spacer()
            Image(systemName: "location.north.circle")
                .font(.system(size: 25, weight: .light))
                .foregroundStyle(.white.opacity(0.8))
                .frame(width: 44, height: 44)
                .background(.white.opacity(0.055), in: Circle())
                .overlay(Circle().stroke(.white.opacity(0.08), lineWidth: 1))
        }
        .padding(.horizontal, 22)
        .padding(.top, 12)
        .padding(.bottom, 18)
    }

    private var overview: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 18) {
                ZStack(alignment: .bottomLeading) {
                    RoundedRectangle(cornerRadius: 26)
                        .fill(
                            LinearGradient(
                                colors: [
                                    Color(red: 0.10, green: 0.28, blue: 0.34),
                                    Color(red: 0.12, green: 0.12, blue: 0.24),
                                    Color(red: 0.22, green: 0.08, blue: 0.20)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                    Circle()
                        .fill(accent.opacity(0.12))
                        .frame(width: 210, height: 210)
                        .blur(radius: 2)
                        .offset(x: 210, y: -70)
                    VStack(alignment: .leading, spacing: 10) {
                        Text("YOUR LEONIDA")
                            .font(.system(size: 10, weight: .bold, design: .monospaced))
                            .tracking(2)
                            .foregroundStyle(accent)
                        Text("Każdy szczegół.
Żadna strata.")
                            .font(.system(size: 29, weight: .bold, design: .rounded))
                            .foregroundStyle(.white)
                        Text("Śledź postęp i pilnuj rzeczy, których nie da się później zdobyć.")
                            .font(.system(size: 13, weight: .medium))
                            .foregroundStyle(.white.opacity(0.72))
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .padding(22)
                }
                .frame(height: 205)
                .clipShape(RoundedRectangle(cornerRadius: 26))

                HStack(spacing: 10) {
                    statCard(value: "\(completedCount)", label: "UKOŃCZONE", symbol: "checkmark.circle")
                    statCard(value: "\(entries.count)", label: "W BAZIE", symbol: "square.stack.3d.up")
                    statCard(value: "—", label: "POSTĘP", symbol: "chart.bar")
                }

                VStack(alignment: .leading, spacing: 12) {
                    sectionHeading("CENTRUM DOWODZENIA", detail: "STATUS")
                    HStack(spacing: 12) {
                        Image(systemName: "checkmark.shield")
                            .font(.system(size: 20))
                            .foregroundStyle(accent)
                            .frame(width: 42, height: 42)
                            .background(accent.opacity(0.10), in: RoundedRectangle(cornerRadius: 13))
                        VStack(alignment: .leading, spacing: 3) {
                            Text("Baza danych w przygotowaniu")
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundStyle(.white)
                            Text("Nie dodajemy niepotwierdzonych lokacji ani aktywności.")
                                .font(.system(size: 11))
                                .foregroundStyle(.white.opacity(0.55))
                        }
                        Spacer(minLength: 0)
                    }
                    .padding(15)
                    .background(Color.white.opacity(0.045), in: RoundedRectangle(cornerRadius: 18))
                    .overlay(RoundedRectangle(cornerRadius: 18).stroke(.white.opacity(0.07), lineWidth: 1))
                }

                VStack(alignment: .leading, spacing: 12) {
                    sectionHeading("SZYBKI DOSTĘP", detail: "5 MODUŁÓW")
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                        quickTile("Mapa", subtitle: "Leonida", symbol: "map", tab: .map)
                        quickTile("Checklist", subtitle: "100% gry", symbol: "checklist", tab: .checklist)
                        quickTile("Poradniki", subtitle: "Bez spoilerów", symbol: "book.closed", tab: .guides)
                        quickTile("Kolekcje", subtitle: "Rzeczy do zdobycia", symbol: "shippingbox", tab: .collections)
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 22)
        }
    }

    private var checklist: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                sectionHeading("CHECKLISTA", detail: "OFFLINE")
                Text("Twoje postępy będą zapisywane lokalnie na iPhonie. Wpisy trafią tutaj dopiero po weryfikacji ich wymagań i dostępności.")
                    .font(.system(size: 14))
                    .foregroundStyle(.white.opacity(0.62))
                    .lineSpacing(4)
                emptyPanel(symbol: "checklist", title: "Lista jest jeszcze pusta", subtitle: "Przygotowujemy zweryfikowaną bazę zadań i znajdziek.")
            }
            .padding(20)
        }
    }

    private func emptyState(title: String, subtitle: String, symbol: String) -> some View {
        VStack(spacing: 14) {
            Spacer()
            Image(systemName: symbol)
                .font(.system(size: 34, weight: .light))
                .foregroundStyle(accent)
                .frame(width: 78, height: 78)
                .background(accent.opacity(0.09), in: RoundedRectangle(cornerRadius: 24))
            Text(title)
                .font(.system(size: 22, weight: .bold, design: .rounded))
                .foregroundStyle(.white)
            Text(subtitle)
                .font(.system(size: 13))
                .foregroundStyle(.white.opacity(0.55))
                .multilineTextAlignment(.center)
                .frame(maxWidth: 280)
            Spacer()
        }
        .padding(24)
    }

    private var tabBar: some View {
        HStack(spacing: 0) {
            ForEach(CompanionTab.allCases) { tab in
                Button {
                    selectedTab = tab
                } label: {
                    VStack(spacing: 5) {
                        Image(systemName: tab.symbol)
                            .font(.system(size: 17, weight: selectedTab == tab ? .semibold : .regular))
                        Text(tab.rawValue)
                            .font(.system(size: 9, weight: .semibold))
                    }
                    .foregroundStyle(selectedTab == tab ? accent : .white.opacity(0.42))
                    .frame(maxWidth: .infinity)
                    .padding(.top, 12)
                    .padding(.bottom, 9)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
        .background(.ultraThinMaterial)
        .overlay(alignment: .top) {
            Rectangle().fill(.white.opacity(0.08)).frame(height: 0.5)
        }
    }

    private func statCard(value: String, label: String, symbol: String) -> some View {
        VStack(alignment: .leading, spacing: 9) {
            Image(systemName: symbol)
                .font(.system(size: 14))
                .foregroundStyle(accent)
            Text(value)
                .font(.system(size: 23, weight: .bold, design: .rounded).monospacedDigit())
                .foregroundStyle(.white)
            Text(label)
                .font(.system(size: 8, weight: .bold, design: .monospaced))
                .tracking(1)
                .foregroundStyle(.white.opacity(0.45))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .background(Color.white.opacity(0.045), in: RoundedRectangle(cornerRadius: 17))
        .overlay(RoundedRectangle(cornerRadius: 17).stroke(.white.opacity(0.06), lineWidth: 1))
    }

    private func sectionHeading(_ title: String, detail: String) -> some View {
        HStack {
            Text(title)
                .font(.system(size: 10, weight: .bold, design: .monospaced))
                .tracking(1.7)
                .foregroundStyle(.white.opacity(0.76))
            Spacer()
            Text(detail)
                .font(.system(size: 9, weight: .bold, design: .monospaced))
                .foregroundStyle(accent.opacity(0.8))
        }
    }

    private func quickTile(_ title: String, subtitle: String, symbol: String, tab: CompanionTab) -> some View {
        Button {
            selectedTab = tab
        } label: {
            HStack(spacing: 11) {
                Image(systemName: symbol)
                    .font(.system(size: 17))
                    .foregroundStyle(accent)
                    .frame(width: 38, height: 38)
                    .background(accent.opacity(0.09), in: RoundedRectangle(cornerRadius: 12))
                VStack(alignment: .leading, spacing: 3) {
                    Text(title).font(.system(size: 13, weight: .semibold)).foregroundStyle(.white)
                    Text(subtitle).font(.system(size: 10)).foregroundStyle(.white.opacity(0.45))
                }
                Spacer(minLength: 0)
            }
            .padding(12)
            .background(Color.white.opacity(0.045), in: RoundedRectangle(cornerRadius: 17))
            .overlay(RoundedRectangle(cornerRadius: 17).stroke(.white.opacity(0.06), lineWidth: 1))
        }
        .buttonStyle(.plain)
    }

    private func emptyPanel(symbol: String, title: String, subtitle: String) -> some View {
        VStack(spacing: 10) {
            Image(systemName: symbol).font(.system(size: 25)).foregroundStyle(accent)
            Text(title).font(.system(size: 15, weight: .semibold)).foregroundStyle(.white)
            Text(subtitle).font(.system(size: 12)).foregroundStyle(.white.opacity(0.5)).multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(28)
        .background(Color.white.opacity(0.045), in: RoundedRectangle(cornerRadius: 20))
    }

    private var completedCount: Int {
        entries.filter(\.isCompleted).count
    }
}
