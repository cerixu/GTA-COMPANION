import SwiftUI
import SwiftData
import UIKit

private enum LeonidaMapStyle {
    static let background = Color(red: 0.035, green: 0.045, blue: 0.075)
    static let panel = Color(red: 0.075, green: 0.085, blue: 0.12)
    static let accent = Color(red: 0.30, green: 0.88, blue: 0.92)
    static let muted = Color.white.opacity(0.58)
    static let mapURL = URL(string: "https://api.gtadb.org/staticmap?gta=6&x=0&y=0&w=2048&h=2048&scale=0.0625")!
    static let dataURL = URL(string: "https://raw.githubusercontent.com/rolux/gtadb.org/main/map/data/6/landmarks.json")!
}

private struct LeonidaLandmark: Identifiable, Hashable {
    let id: String
    let name: String
    let x: Double
    let y: Double
    let tags: [String]
    let realWorldAddress: String

    private var normalizedTags: Set<String> {
        Set(tags.map { $0.lowercased().trimmingCharacters(in: CharacterSet(charactersIn: "#@ ")) })
    }

    var category: String {
        if normalizedTags.contains("hotel") { return "Hotele" }
        if normalizedTags.contains("restaurant") { return "Restauracje" }
        if normalizedTags.contains("transportation") { return "Transport" }
        if normalizedTags.contains("retail") { return "Handel" }
        if normalizedTags.contains("residential") { return "Mieszkalne" }
        if normalizedTags.contains("leisure") { return "Rekreacja" }
        if normalizedTags.contains("natural") { return "Przyroda" }
        if normalizedTags.contains("government") { return "Administracja" }
        if normalizedTags.contains("industrial") || normalizedTags.contains("utilities") || normalizedTags.contains("agriculture") {
            return "Infrastruktura"
        }
        if normalizedTags.contains("construction") { return "Budowa" }
        return "Pozostałe"
    }

    var markerColor: Color {
        switch category {
        case "Hotele": return Color(red: 0.96, green: 0.40, blue: 0.72)
        case "Restauracje": return Color(red: 1.00, green: 0.68, blue: 0.28)
        case "Transport": return Color(red: 0.30, green: 0.82, blue: 0.94)
        case "Handel": return Color(red: 0.55, green: 0.68, blue: 1.00)
        case "Mieszkalne": return Color(red: 0.72, green: 0.52, blue: 0.96)
        case "Rekreacja": return Color(red: 0.40, green: 0.86, blue: 0.56)
        case "Przyroda": return Color(red: 0.35, green: 0.76, blue: 0.48)
        case "Administracja": return Color(red: 0.88, green: 0.48, blue: 0.38)
        case "Infrastruktura": return Color(red: 0.82, green: 0.72, blue: 0.42)
        case "Budowa": return Color(red: 0.72, green: 0.62, blue: 0.48)
        default: return Color(red: 0.92, green: 0.78, blue: 0.44)
        }
    }
    var mapPoint: CGPoint {
        CGPoint(x: (x + 16_384) / 32_768, y: (16_384 - y) / 32_768)
    }
}

struct InteractiveMapView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \MapBookmark.createdAt, order: .reverse) private var bookmarks: [MapBookmark]
    @State private var landmarks: [LeonidaLandmark] = []
    @State private var mapImage: UIImage?
    @State private var isMapLoading = true
    @State private var mapLoadError: String?
    @State private var isUsingCachedLandmarks = false
    @State private var isUsingCachedMap = false
    @State private var isLoading = true
    @State private var loadError: String?
    @State private var search = ""
    @State private var selectedCategory = "Wszystko"
    @State private var selectedLandmark: LeonidaLandmark?
    @State private var showPointList = false
    @State private var zoom: CGFloat = 1
    @State private var savedZoom: CGFloat = 1
    @State private var offset: CGSize = .zero
    @State private var savedOffset: CGSize = .zero

    private let categories = ["Wszystko", "Zapisane", "Hotele", "Restauracje", "Transport", "Handel", "Mieszkalne", "Rekreacja", "Przyroda", "Administracja", "Infrastruktura", "Budowa", "Pozostałe"]

    private var savedLandmarkIDs: Set<String> {
        Set(bookmarks.map(\.landmarkID))
    }

    private var visitedLandmarkIDs: Set<String> {
        Set(bookmarks.filter(\.isVisited).map(\.landmarkID))
    }

    private var filteredLandmarks: [LeonidaLandmark] {
        landmarks.filter { landmark in
            let matchesCategory: Bool
            if selectedCategory == "Wszystko" {
                matchesCategory = true
            } else if selectedCategory == "Zapisane" {
                matchesCategory = savedLandmarkIDs.contains(landmark.id)
            } else {
                matchesCategory = landmark.category == selectedCategory
            }
            return matchesCategory &&
                (search.isEmpty ||
                 landmark.name.localizedCaseInsensitiveContains(search) ||
                 landmark.id.localizedCaseInsensitiveContains(search) ||
                 landmark.realWorldAddress.localizedCaseInsensitiveContains(search) ||
                 landmark.tags.joined(separator: " ").localizedCaseInsensitiveContains(search))
        }
    }

    private func bookmark(for landmark: LeonidaLandmark) -> MapBookmark? {
        bookmarks.first { $0.landmarkID == landmark.id }
    }

    private func toggleBookmark(for landmark: LeonidaLandmark) {
        if let existing = bookmark(for: landmark) {
            modelContext.delete(existing)
        } else {
            modelContext.insert(MapBookmark(
                id: landmark.id,
                landmarkID: landmark.id,
                title: landmark.name,
                category: landmark.category,
                x: landmark.x,
                y: landmark.y
            ))
        }
        try? modelContext.save()
    }

    private func toggleVisited(for landmark: LeonidaLandmark) {
        if let existing = bookmark(for: landmark) {
            existing.isVisited.toggle()
        } else {
            modelContext.insert(MapBookmark(
                id: landmark.id,
                landmarkID: landmark.id,
                title: landmark.name,
                category: landmark.category,
                x: landmark.x,
                y: landmark.y,
                isVisited: true
            ))
        }
        try? modelContext.save()
    }

    var body: some View {
        VStack(spacing: 0) {
            header
            searchBar
            categoryBar
            mapArea
            footer
        }
        .background(LeonidaMapStyle.background)
        .task { await loadLandmarks() }
        .task { await loadMapImage() }
        .sheet(item: $selectedLandmark) { landmark in
            landmarkDetails(landmark)
                .presentationDetents([.medium, .large])
                .presentationDragIndicator(.visible)
        }
    }

    private var header: some View {
        HStack {
            VStack(alignment: .leading, spacing: 3) {
                Text("LEONIDA")
                    .font(.system(size: 17, weight: .black, design: .rounded))
                    .tracking(1.2)
                    .foregroundStyle(.white)
                Text("MAPA GRY • SPOŁECZNOŚCIOWE DANE GTADB")
                    .font(.system(size: 8, weight: .bold, design: .monospaced))
                    .tracking(0.8)
                    .foregroundStyle(LeonidaMapStyle.accent)
            }
            Spacer()
            Button {
                withAnimation(.spring(response: 0.25)) { showPointList.toggle() }
            } label: {
                Image(systemName: showPointList ? "map.fill" : "list.bullet")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(showPointList ? Color.black : .white)
                    .frame(width: 38, height: 38)
                    .background(showPointList ? LeonidaMapStyle.accent : .white.opacity(0.08), in: Circle())
            }
            .accessibilityLabel(showPointList ? "Ukryj listę punktów" : "Pokaż listę punktów")
            Button {
                withAnimation(.spring(response: 0.3)) {
                    zoom = 1
                    savedZoom = 1
                    offset = .zero
                    savedOffset = .zero
                }
            } label: {
                Image(systemName: "arrow.up.left.and.arrow.down.right")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(.white)
                    .frame(width: 38, height: 38)
                    .background(.white.opacity(0.08), in: Circle())
            }
            .accessibilityLabel("Resetuj przybliżenie")
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 9)
    }

    private var searchBar: some View {
        HStack(spacing: 9) {
            Image(systemName: "magnifyingglass").foregroundStyle(LeonidaMapStyle.muted)
            TextField("Szukaj miejsca lub punktu…", text: $search)
                .font(.system(size: 13))
                .foregroundStyle(.white)
                .autocorrectionDisabled()
            if !search.isEmpty {
                Button { search = "" } label: {
                    Image(systemName: "xmark.circle.fill").foregroundStyle(LeonidaMapStyle.muted)
                }
            }
        }
        .padding(.horizontal, 12)
        .frame(height: 42)
        .background(LeonidaMapStyle.panel, in: RoundedRectangle(cornerRadius: 12))
        .padding(.horizontal, 15)
        .padding(.bottom, 8)
    }

    private var categoryBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 7) {
                ForEach(categories, id: \.self) { category in
                    Button { selectedCategory = category } label: {
                        Text(category.uppercased())
                            .font(.system(size: 9, weight: .bold, design: .monospaced))
                            .foregroundStyle(selectedCategory == category ? Color.black : .white.opacity(0.72))
                            .padding(.horizontal, 11)
                            .padding(.vertical, 8)
                            .background(selectedCategory == category ? LeonidaMapStyle.accent : Color.white.opacity(0.07), in: Capsule())
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 15)
        }
        .padding(.bottom, 8)
    }

    private var mapArea: some View {
        GeometryReader { proxy in
            let viewport = proxy.size
            let side = min(viewport.width, viewport.height)
            let center = CGPoint(x: viewport.width / 2, y: viewport.height / 2)
            let mapOrigin = CGPoint(x: center.x - side / 2, y: center.y - side / 2)

            ZStack {
                Rectangle().fill(Color(red: 0.035, green: 0.055, blue: 0.085))

                ZStack {
                    Group {
                        if let mapImage {
                            Image(uiImage: mapImage)
                                .resizable()
                                .interpolation(.high)
                                .scaledToFit()
                        } else if isMapLoading {
                            ProgressView().tint(LeonidaMapStyle.accent)
                        } else {
                            VStack(spacing: 9) {
                                Image(systemName: "map").font(.system(size: 34))
                                Text("Nie udało się wczytać mapy")
                                    .font(.system(size: 12, weight: .semibold))
                                Text(mapLoadError ?? "Sprawdź połączenie z internetem")
                                    .font(.system(size: 9))
                                    .foregroundStyle(LeonidaMapStyle.muted)
                                    .multilineTextAlignment(.center)
                                Button {
                                    Task { await loadMapImage() }
                                } label: {
                                    Label("Ponów", systemImage: "arrow.clockwise")
                                        .font(.system(size: 10, weight: .bold))
                                        .foregroundStyle(LeonidaMapStyle.accent)
                                }
                            }
                            .foregroundStyle(.white.opacity(0.8))
                            .padding(18)
                        }
                    }
                    .frame(width: side, height: side)

                    Canvas { context, canvasSize in
                        for landmark in filteredLandmarks {
                            let point = CGPoint(
                                x: landmark.mapPoint.x * canvasSize.width,
                                y: landmark.mapPoint.y * canvasSize.height
                            )
                            let radius: CGFloat = selectedLandmark?.id == landmark.id ? 7 : 3.2
                            let rect = CGRect(
                                x: point.x - radius,
                                y: point.y - radius,
                                width: radius * 2,
                                height: radius * 2
                            )
                            let color: Color
                            if selectedLandmark?.id == landmark.id {
                                color = LeonidaMapStyle.accent
                            } else if visitedLandmarkIDs.contains(landmark.id) {
                                color = Color(red: 0.35, green: 0.88, blue: 0.55)
                            } else if savedLandmarkIDs.contains(landmark.id) {
                                color = LeonidaMapStyle.accent
                            } else {
                                color = landmark.markerColor
                            }
                            context.fill(
                                Path(ellipseIn: rect),
                                with: .color(color.opacity(selectedLandmark?.id == landmark.id ? 1 : 0.9))
                            )
                            if selectedLandmark?.id == landmark.id {
                                let ring = CGRect(
                                    x: point.x - 12,
                                    y: point.y - 12,
                                    width: 24,
                                    height: 24
                                )
                                context.stroke(
                                    Path(ellipseIn: ring),
                                    with: .color(LeonidaMapStyle.accent.opacity(0.8)),
                                    lineWidth: 1.5
                                )
                            }
                        }
                    }
                    .frame(width: side, height: side)
                    .allowsHitTesting(false)
                }
                .frame(width: side, height: side)
                .scaleEffect(zoom)
                .offset(offset)
                .position(center)

                if showPointList {
                    VStack(alignment: .leading, spacing: 0) {
                        HStack {
                            Text("PUNKTY NA MAPIE")
                                .font(.system(size: 9, weight: .black, design: .monospaced))
                                .tracking(1)
                                .foregroundStyle(LeonidaMapStyle.accent)
                            Spacer()
                            Text("\(filteredLandmarks.count)")
                                .font(.system(size: 10, weight: .bold, design: .monospaced))
                                .foregroundStyle(LeonidaMapStyle.muted)
                        }
                        .padding(.horizontal, 13)
                        .padding(.vertical, 11)
                        ScrollView {
                            LazyVStack(spacing: 0) {
                                ForEach(filteredLandmarks) { landmark in
                                    Button {
                                        selectedLandmark = landmark
                                        withAnimation(.spring(response: 0.28)) { showPointList = false }
                                    } label: {
                                        HStack(spacing: 10) {
                                            Circle()
                                                .fill(landmark.markerColor)
                                                .frame(width: 7, height: 7)
                                            VStack(alignment: .leading, spacing: 3) {
                                                Text(landmark.name)
                                                    .font(.system(size: 11, weight: .semibold))
                                                    .foregroundStyle(.white)
                                                    .lineLimit(1)
                                                Text("\(landmark.category.uppercased())  •  \(landmark.id)")
                                                    .font(.system(size: 8, weight: .medium, design: .monospaced))
                                                    .foregroundStyle(LeonidaMapStyle.muted)
                                            }
                                            Spacer(minLength: 4)
                                            if selectedLandmark?.id == landmark.id {
                                                Image(systemName: "scope")
                                                    .font(.system(size: 11, weight: .semibold))
                                                    .foregroundStyle(LeonidaMapStyle.accent)
                                            }
                                        }
                                        .padding(.horizontal, 13)
                                        .padding(.vertical, 9)
                                        .contentShape(Rectangle())
                                    }
                                    .buttonStyle(.plain)
                                    Rectangle()
                                        .fill(.white.opacity(0.055))
                                        .frame(height: 0.5)
                                        .padding(.leading, 30)
                                }
                            }
                        }
                    }
                    .frame(width: min(viewport.width - 28, 310), height: min(viewport.height * 0.68, 440))
                    .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 16).stroke(.white.opacity(0.12), lineWidth: 1))
                    .padding(12)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                    .transition(.move(edge: .leading).combined(with: .opacity))
                }

                VStack {
                    Spacer()
                    HStack {
                        Spacer()
                        VStack(spacing: 1) {
                            mapControl("plus") {
                                withAnimation(.easeOut(duration: 0.18)) {
                                    zoom = min(5, zoom + 0.35)
                                    savedZoom = zoom
                                    offset = clampedOffset(offset, side: side, viewport: viewport, zoom: zoom)
                                    savedOffset = offset
                                }
                            }
                            Rectangle()
                                .fill(.white.opacity(0.12))
                                .frame(height: 0.5)
                                .padding(.horizontal, 7)
                            mapControl("minus") {
                                withAnimation(.easeOut(duration: 0.18)) {
                                    zoom = max(1, zoom - 0.35)
                                    savedZoom = zoom
                                    offset = clampedOffset(offset, side: side, viewport: viewport, zoom: zoom)
                                    savedOffset = offset
                                }
                            }
                        }
                        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 12))
                        .padding(12)
                    }
                }
            }
            .contentShape(Rectangle())
            .clipped()
            .gesture(
                SpatialTapGesture()
                    .onEnded { value in
                        let unscaled = CGPoint(
                            x: (value.location.x - center.x - offset.width) / zoom + center.x,
                            y: (value.location.y - center.y - offset.height) / zoom + center.y
                        )
                        let mapLocation = CGPoint(
                            x: unscaled.x - mapOrigin.x,
                            y: unscaled.y - mapOrigin.y
                        )
                        guard mapLocation.x >= 0, mapLocation.y >= 0,
                              mapLocation.x <= side, mapLocation.y <= side else { return }

                        let nearest = filteredLandmarks.min { a, b in
                            distance(a.mapPoint, mapLocation, side: side) <
                            distance(b.mapPoint, mapLocation, side: side)
                        }
                        if let nearest, distance(nearest.mapPoint, mapLocation, side: side) < max(5, 22 / zoom) {
                            selectedLandmark = nearest
                        }
                    }
            )
            .simultaneousGesture(
                DragGesture(minimumDistance: 8)
                    .onChanged { value in
                        offset = CGSize(
                            width: savedOffset.width + value.translation.width,
                            height: savedOffset.height + value.translation.height
                        )
                    }
                    .onEnded { _ in
                        offset = clampedOffset(offset, side: side, viewport: viewport, zoom: zoom)
                        savedOffset = offset
                    }
            )
            .onChange(of: selectedLandmark?.id) { _, selectedID in
                guard let selectedID,
                      let landmark = landmarks.first(where: { $0.id == selectedID }) else { return }
                focusLandmark(landmark, center: center, mapOrigin: mapOrigin, side: side)
            }
            .simultaneousGesture(
                MagnifyGesture()
                    .onChanged { value in
                        zoom = min(5, max(1, savedZoom * value.magnification))
                    }
                    .onEnded { _ in
                        savedZoom = zoom
                        offset = clampedOffset(offset, side: side, viewport: viewport, zoom: zoom)
                        savedOffset = offset
                    }
            )
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(.black)
    }

    private var footer: some View {
        HStack(spacing: 9) {
            Circle().fill(loadError == nil ? LeonidaMapStyle.accent : Color.orange).frame(width: 6, height: 6)
            VStack(alignment: .leading, spacing: 3) {
                Text(isLoading ? "WCZYTYWANIE PUNKTÓW…" : "\(filteredLandmarks.count) PUNKTÓW NA MAPIE")
                    .font(.system(size: 9, weight: .bold, design: .monospaced))
                    .foregroundStyle(.white.opacity(0.85))
                Text("\(bookmarks.count) ZAPISANE  •  \(bookmarks.filter(\.isVisited).count) ODWIEDZONE")
                    .font(.system(size: 7, weight: .semibold, design: .monospaced))
                    .foregroundStyle(LeonidaMapStyle.muted)
                if isUsingCachedMap || isUsingCachedLandmarks {
                    Text("TRYB OFFLINE • DANE Z PAMIĘCI")
                        .font(.system(size: 7, weight: .bold, design: .monospaced))
                        .foregroundStyle(LeonidaMapStyle.accent)
                }
            }
            Spacer(minLength: 4)
            if loadError != nil {
                Button {
                    Task { await loadLandmarks() }
                } label: {
                    Label("Ponów", systemImage: "arrow.clockwise")
                        .font(.system(size: 9, weight: .bold))
                        .foregroundStyle(LeonidaMapStyle.accent)
                }
                .buttonStyle(.plain)
            }
            VStack(alignment: .trailing, spacing: 2) {
                Text("GTADB • CC BY 4.0")
                    .font(.system(size: 8, weight: .bold, design: .monospaced))
                    .foregroundStyle(LeonidaMapStyle.muted)
                Text("SZCZYPANIE = ZOOM")
                    .font(.system(size: 7, weight: .semibold, design: .monospaced))
                    .foregroundStyle(LeonidaMapStyle.muted.opacity(0.8))
            }
        }
        .padding(.horizontal, 15)
        .padding(.vertical, 9)
        .background(LeonidaMapStyle.panel)
        .overlay(alignment: .top) { Rectangle().fill(.white.opacity(0.07)).frame(height: 0.5) }
    }

    private func mapControl(_ symbol: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(.white)
                .frame(width: 38, height: 36)
        }
        .buttonStyle(.plain)
    }

    private func distance(_ point: CGPoint, _ location: CGPoint, side: CGFloat) -> CGFloat {
        hypot(point.x * side - location.x, point.y * side - location.y)
    }

    private func clampedOffset(_ proposed: CGSize, side: CGFloat, viewport: CGSize, zoom: CGFloat) -> CGSize {
        let horizontalLimit = max(0, (side * zoom - viewport.width) / 2)
        let verticalLimit = max(0, (side * zoom - viewport.height) / 2)
        return CGSize(
            width: min(horizontalLimit, max(-horizontalLimit, proposed.width)),
            height: min(verticalLimit, max(-verticalLimit, proposed.height))
        )
    }

    private func focusLandmark(_ landmark: LeonidaLandmark, center: CGPoint, mapOrigin: CGPoint, side: CGFloat) {
        if zoom < 2 {
            zoom = 2
            savedZoom = 2
        }
        let point = CGPoint(
            x: mapOrigin.x + landmark.mapPoint.x * side,
            y: mapOrigin.y + landmark.mapPoint.y * side
        )
        let proposed = CGSize(
            width: -(point.x - center.x) * zoom,
            height: -(point.y - center.y) * zoom
        )
        withAnimation(.spring(response: 0.38, dampingFraction: 0.82)) {
            offset = clampedOffset(proposed, side: side, viewport: CGSize(width: center.x * 2, height: center.y * 2), zoom: zoom)
            savedOffset = offset
        }
    }

    private func landmarkDetails(_ landmark: LeonidaLandmark) -> some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 13) {
            Text("PUNKT NA MAPIE")
                .font(.system(size: 9, weight: .bold, design: .monospaced))
                .tracking(1.3)
                .foregroundStyle(LeonidaMapStyle.accent)
            Text(landmark.name)
                .font(.system(size: 22, weight: .bold, design: .rounded))
                .foregroundStyle(.white)
            Text("ID: \(landmark.id)  •  \(landmark.category.uppercased())")
                .font(.system(size: 10, weight: .bold, design: .monospaced))
                .foregroundStyle(LeonidaMapStyle.muted)
            Text("Współrzędne gry: X \(Int(landmark.x)), Y \(Int(landmark.y))")
                .font(.system(size: 12, design: .monospaced))
                .foregroundStyle(.white.opacity(0.85))
            if !landmark.realWorldAddress.isEmpty {
                VStack(alignment: .leading, spacing: 4) {
                    Text("ODPOWIEDNIK W RZECZYWISTOŚCI")
                        .font(.system(size: 8, weight: .bold, design: .monospaced))
                        .tracking(0.8)
                        .foregroundStyle(LeonidaMapStyle.accent)
                    Text(landmark.realWorldAddress)
                        .font(.system(size: 11))
                        .foregroundStyle(.white.opacity(0.82))
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            if !landmark.tags.isEmpty {
                Text(landmark.tags.joined(separator: "  ·  "))
                    .font(.system(size: 11))
                    .foregroundStyle(LeonidaMapStyle.muted)
            }
            HStack(spacing: 10) {
                Button {
                    toggleBookmark(for: landmark)
                } label: {
                    Label(bookmark(for: landmark) == nil ? "Zapisz miejsce" : "Usuń zapis", systemImage: bookmark(for: landmark) == nil ? "bookmark" : "bookmark.fill")
                        .font(.system(size: 11, weight: .semibold))
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .tint(LeonidaMapStyle.accent)
                .foregroundStyle(.black)

                Button {
                    toggleVisited(for: landmark)
                } label: {
                    Label(bookmark(for: landmark)?.isVisited == true ? "Odwiedzone" : "Odwiedź", systemImage: bookmark(for: landmark)?.isVisited == true ? "checkmark.circle.fill" : "checkmark.circle")
                        .font(.system(size: 11, weight: .semibold))
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
                .tint(LeonidaMapStyle.accent)
            }
            Text("Pozycja pochodzi ze społecznościowej bazy GTADB. To nie jest oficjalna mapa Rockstar.")
                .font(.system(size: 10))
                .foregroundStyle(LeonidaMapStyle.muted)
            }
            .padding(22)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .background(LeonidaMapStyle.background)
    }

    private func cacheURL(named name: String) -> URL {
        let directory = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("GTACompanionMapCache", isDirectory: true)
        try? FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        return directory.appendingPathComponent(name)
    }

    @MainActor
    private func loadMapImage() async {
        isMapLoading = true
        mapLoadError = nil
        let imageCacheURL = cacheURL(named: "leonida-map-v1.png")
        if let cachedData = try? Data(contentsOf: imageCacheURL),
           let cachedImage = UIImage(data: cachedData) {
            mapImage = cachedImage
            isUsingCachedMap = true
        }

        do {
            var request = URLRequest(url: LeonidaMapStyle.mapURL, cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: 35)
            request.setValue("image/*", forHTTPHeaderField: "Accept")
            let (data, response) = try await URLSession.shared.data(for: request)
            guard (response as? HTTPURLResponse)?.statusCode == 200,
                  let image = UIImage(data: data) else {
                throw URLError(.cannotDecodeContentData)
            }
            mapImage = image
            try? data.write(to: imageCacheURL, options: .atomic)
            isUsingCachedMap = false
            isMapLoading = false
        } catch {
            if mapImage == nil {
                mapLoadError = error.localizedDescription
            }
            isMapLoading = false
        }
    }

    @MainActor
    private func loadLandmarks() async {
        isLoading = true
        loadError = nil
        let dataCacheURL = cacheURL(named: "leonida-landmarks-v1.json")
        var data: Data
        do {
            var request = URLRequest(url: LeonidaMapStyle.dataURL, cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: 30)
            request.setValue("application/json", forHTTPHeaderField: "Accept")
            let (downloadedData, response) = try await URLSession.shared.data(for: request)
            guard (response as? HTTPURLResponse)?.statusCode == 200 else {
                throw URLError(.badServerResponse)
            }
            data = downloadedData
            try data.write(to: dataCacheURL, options: .atomic)
            isUsingCachedLandmarks = false
        } catch {
            guard let cachedData = try? Data(contentsOf: dataCacheURL) else {
                loadError = error.localizedDescription
                isLoading = false
                return
            }
            data = cachedData
            isUsingCachedLandmarks = true
        }

        do {
            let object = try JSONSerialization.jsonObject(with: data)
            guard let dictionary = object as? [String: [Any]] else {
                throw URLError(.cannotParseResponse)
            }
            let parsed = dictionary.compactMap { key, values -> LeonidaLandmark? in
                guard values.count > 6,
                      let name = values[0] as? String,
                      let coords = values[1] as? [NSNumber],
                      coords.count >= 2 else { return nil }
                let x = coords[0].doubleValue
                let y = coords[1].doubleValue
                guard x.isFinite, y.isFinite,
                      (-16_384...16_384).contains(x),
                      (-16_384...16_384).contains(y) else { return nil }
                let tags = values[6] as? [String] ?? []
                let realWorldAddress = values[3] as? String ?? ""
                return LeonidaLandmark(
                    id: key,
                    name: name.components(separatedBy: ",").first ?? name,
                    x: x,
                    y: y,
                    tags: tags,
                    realWorldAddress: realWorldAddress
                )
            }
            .sorted { $0.id.localizedStandardCompare($1.id) == .orderedAscending }
            guard !parsed.isEmpty else { throw URLError(.cannotParseResponse) }
            landmarks = parsed
        } catch {
            loadError = error.localizedDescription
        }
        isLoading = false
    }
}
