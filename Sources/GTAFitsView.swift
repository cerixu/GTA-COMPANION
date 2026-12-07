import SwiftUI
import SwiftData
import PhotosUI
import UIKit

private enum FitsPalette {
    static let panel = Color(red: 0.075, green: 0.085, blue: 0.12)
    static let accent = Color(red: 0.30, green: 0.88, blue: 0.92)
    static let muted = Color.white.opacity(0.52)
}

struct GTAFitsView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \FitOutfit.createdAt, order: .reverse) private var outfits: [FitOutfit]
    @State private var section = "Odkrywaj"
    @State private var showingCreator = false
    @State private var selectedOutfit: FitOutfit?
    @State private var search = ""
    @State private var showingFavoritesOnly = false
    @State private var sortMode = "Najnowsze"

    private let sections = ["Odkrywaj", "Kreator", "Moja szafa", "Profil"]
    private var filtered: [FitOutfit] {
        let matches = outfits.filter {
            (!showingFavoritesOnly || $0.isFavorite) &&
            (search.isEmpty || $0.name.localizedCaseInsensitiveContains(search) ||
             $0.style.localizedCaseInsensitiveContains(search) ||
             $0.character.localizedCaseInsensitiveContains(search) ||
             $0.top.localizedCaseInsensitiveContains(search) ||
             $0.bottom.localizedCaseInsensitiveContains(search) ||
             $0.shoes.localizedCaseInsensitiveContains(search) ||
             $0.accessory.localizedCaseInsensitiveContains(search) ||
             $0.hairstyle.localizedCaseInsensitiveContains(search) ||
             $0.notes.localizedCaseInsensitiveContains(search))
        }
        switch sortMode {
        case "Nazwa A–Z": return matches.sorted { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
        case "Postać": return matches.sorted { $0.character < $1.character }
        case "Ulubione": return matches.sorted { $0.isFavorite && !$1.isFavorite }
        default: return matches.sorted { $0.createdAt > $1.createdAt }
        }
    }

    var body: some View {
        VStack(spacing: 14) {
            header
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(sections, id: \.self) { item in
                        Button {
                            section = item
                            if item == "Kreator" { showingCreator = true }
                        } label: {
                            Text(item.uppercased())
                                .font(.system(size: 9, weight: .bold, design: .monospaced))
                                .tracking(0.8)
                                .foregroundStyle(section == item ? Color.black : .white.opacity(0.68))
                                .padding(.horizontal, 13).padding(.vertical, 10)
                                .background(section == item ? FitsPalette.accent : Color.white.opacity(0.07), in: Capsule())
                        }.buttonStyle(.plain)
                    }
                }.padding(.horizontal, 19)
            }
            Group {
                switch section {
                case "Moja szafa": wardrobe
                case "Profil": profile
                default: discover
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .sheet(isPresented: $showingCreator) {
            FitCreatorView { outfit in
                modelContext.insert(outfit)
                try? modelContext.save()
                section = "Moja szafa"
            }
        }
        .sheet(item: $selectedOutfit) { outfit in
            FitDetailView(outfit: outfit, onDelete: {
                modelContext.delete(outfit)
                try? modelContext.save()
                selectedOutfit = nil
            }, onDuplicate: {
                let copy = FitOutfit(
                    name: outfit.name + " — kopia",
                    character: outfit.character,
                    style: outfit.style,
                    top: outfit.top,
                    bottom: outfit.bottom,
                    shoes: outfit.shoes,
                    accessory: outfit.accessory,
                    hairstyle: outfit.hairstyle,
                    notes: outfit.notes,
                    imageData: outfit.imageData,
                    isFavorite: outfit.isFavorite
                )
                modelContext.insert(copy)
                try? modelContext.save()
                selectedOutfit = nil
                section = "Moja szafa"
            })
        }
    }

    private var header: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text("PRIVATE STYLE LIBRARY").font(.system(size: 9, weight: .bold, design: .monospaced)).tracking(1.7).foregroundStyle(FitsPalette.accent)
                Text("GTA FITS").font(.system(size: 25, weight: .black, design: .rounded)).foregroundStyle(.white)
            }
            Spacer()
            Button { showingCreator = true } label: {
                Image(systemName: "plus").font(.system(size: 16, weight: .bold)).foregroundStyle(.black)
                    .frame(width: 42, height: 42).background(FitsPalette.accent, in: Circle())
            }.accessibilityLabel("Stwórz stylizację")
        }.padding(.horizontal, 19)
    }

    private var discover: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 15) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("TWÓJ STYL. TWOJA LEONIDA.").font(.system(size: 9, weight: .bold, design: .monospaced)).tracking(1.2).foregroundStyle(FitsPalette.accent)
                    Text("Zbuduj zestaw.\nZachowaj swój styl.").font(.system(size: 27, weight: .bold, design: .rounded)).foregroundStyle(.white)
                    Text("Projektuj outfity Jasona i Lucii. Wszystkie zestawy i zdjęcia pozostają na Twoim iPhonie.")
                        .font(.system(size: 12)).foregroundStyle(FitsPalette.muted)
                }
                .padding(19).frame(maxWidth: .infinity, alignment: .leading)
                .background(LinearGradient(colors: [Color(red: 0.08, green: 0.28, blue: 0.34), Color(red: 0.16, green: 0.08, blue: 0.22)], startPoint: .topLeading, endPoint: .bottomTrailing), in: RoundedRectangle(cornerRadius: 22))
                HStack {
                    Text("TWOJA PRYWATNA KOLEKCJA").font(.system(size: 10, weight: .bold, design: .monospaced)).tracking(1.2)
                    Spacer()
                    Text("OFFLINE").font(.system(size: 8, weight: .bold, design: .monospaced)).foregroundStyle(FitsPalette.accent)
                }.foregroundStyle(.white.opacity(0.8))
                VStack(alignment: .leading, spacing: 7) {
                    Image(systemName: "lock.shield").font(.system(size: 22)).foregroundStyle(FitsPalette.accent)
                    Text("Twoja szafa. Twoje projekty.").font(.system(size: 15, weight: .semibold)).foregroundStyle(.white)
                    Text("Nie ma kont, serwera ani publikowania. Twoje stylizacje i zdjęcia są zapisywane lokalnie i dostępne bez internetu.")
                        .font(.system(size: 11)).foregroundStyle(FitsPalette.muted)
                }.padding(16).frame(maxWidth: .infinity, alignment: .leading).background(FitsPalette.panel, in: RoundedRectangle(cornerRadius: 17))
                HStack {
                    Text("TWOJE OSTATNIE PROJEKTY").font(.system(size: 10, weight: .bold, design: .monospaced)).tracking(1)
                    Spacer()
                    Button("Zobacz wszystkie") { section = "Moja szafa" }.font(.system(size: 10, weight: .semibold)).foregroundStyle(FitsPalette.accent)
                }.foregroundStyle(.white.opacity(0.8))
                if outfits.isEmpty {
                    emptyState
                } else {
                    ForEach(outfits.prefix(3)) { outfit in outfitCard(outfit) }
                }
            }.padding(.horizontal, 19).padding(.bottom, 25)
        }
    }

    private var wardrobe: some View {
        VStack(spacing: 12) {
            HStack {
                TextField("Szukaj stylizacji…", text: $search)
                    .padding(12).background(Color.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 12))
                Button { showingCreator = true } label: {
                    Image(systemName: "plus").foregroundStyle(.black).frame(width: 42, height: 42).background(FitsPalette.accent, in: RoundedRectangle(cornerRadius: 12))
                }
            }.padding(.horizontal, 19)
            HStack(spacing: 8) {
                Button { showingFavoritesOnly = false } label: {
                    Text("Wszystkie")
                        .font(.system(size: 10, weight: .semibold))
                        .foregroundStyle(showingFavoritesOnly ? .white.opacity(0.65) : .black)
                        .padding(.horizontal, 12).padding(.vertical, 8)
                        .background(showingFavoritesOnly ? Color.white.opacity(0.07) : FitsPalette.accent, in: Capsule())
                }
                Button { showingFavoritesOnly = true } label: {
                    Label("Ulubione", systemImage: "star.fill")
                        .font(.system(size: 10, weight: .semibold))
                        .foregroundStyle(showingFavoritesOnly ? .black : .white.opacity(0.65))
                        .padding(.horizontal, 12).padding(.vertical, 8)
                        .background(showingFavoritesOnly ? FitsPalette.accent : Color.white.opacity(0.07), in: Capsule())
                }
                Spacer()
                Menu {
                    ForEach(["Najnowsze", "Nazwa A–Z", "Postać", "Ulubione"], id: \.self) { mode in
                        Button(mode) { sortMode = mode }
                    }
                } label: {
                    Label(sortMode, systemImage: "arrow.up.arrow.down")
                        .font(.system(size: 10, weight: .semibold))
                        .foregroundStyle(FitsPalette.accent)
                }
            }.padding(.horizontal, 19)
            if filtered.isEmpty { emptyState } else {
                ScrollView {
                    LazyVStack(spacing: 10) {
                        ForEach(filtered) { outfit in outfitCard(outfit) }
                    }.padding(.horizontal, 19).padding(.bottom, 20)
                }
            }
        }
    }

    private var profile: some View {
        VStack(spacing: 14) {
            Image(systemName: "person.crop.circle").font(.system(size: 46, weight: .ultraLight)).foregroundStyle(FitsPalette.accent)
            Text("Twój profil GTA Fits").font(.system(size: 19, weight: .bold)).foregroundStyle(.white)
            Text("Prywatne podsumowanie Twojej kolekcji zapisanej na tym iPhonie.")
                .font(.system(size: 12)).foregroundStyle(FitsPalette.muted).multilineTextAlignment(.center)
            HStack(spacing: 10) {
                metric("\(outfits.count)", "PROJEKTY")
                metric("\(outfits.filter { $0.isFavorite }.count)", "ULUBIONE")
            }
        }.padding(25).frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var emptyState: some View {
        VStack(spacing: 10) {
            Image(systemName: "hanger").font(.system(size: 27)).foregroundStyle(FitsPalette.accent)
            Text("Twoja szafa jest pusta").font(.system(size: 15, weight: .semibold)).foregroundStyle(.white)
            Text("Stwórz pierwszy outfit w kreatorze. Zapiszesz go na urządzeniu i wrócisz do edycji, kiedy chcesz.")
                .font(.system(size: 11)).foregroundStyle(FitsPalette.muted).multilineTextAlignment(.center)
            Button("Otwórz kreator") { showingCreator = true }
                .font(.system(size: 12, weight: .bold)).foregroundStyle(.black).padding(.horizontal, 16).padding(.vertical, 10).background(FitsPalette.accent, in: Capsule())
        }.padding(25).frame(maxWidth: .infinity).background(FitsPalette.panel, in: RoundedRectangle(cornerRadius: 18)).padding(.top, 8)
    }

    private func outfitCard(_ outfit: FitOutfit) -> some View {
        HStack(spacing: 0) {
            Button { selectedOutfit = outfit } label: {
                HStack(spacing: 13) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 13).fill(LinearGradient(colors: [Color(red: 0.08, green: 0.30, blue: 0.34), Color(red: 0.22, green: 0.09, blue: 0.25)], startPoint: .topLeading, endPoint: .bottomTrailing))
                        if let data = outfit.imageData, let image = UIImage(data: data) {
                            Image(uiImage: image).resizable().scaledToFill().frame(width: 66, height: 76).clipShape(RoundedRectangle(cornerRadius: 13))
                        } else {
                            Image(systemName: outfit.character == "Lucia" ? "person.crop.circle" : "person.fill").font(.system(size: 24)).foregroundStyle(FitsPalette.accent)
                        }
                    }.frame(width: 66, height: 76).clipShape(RoundedRectangle(cornerRadius: 13))
                    VStack(alignment: .leading, spacing: 5) {
                        Text(outfit.name).font(.system(size: 14, weight: .bold)).foregroundStyle(.white)
                        Text("\(outfit.character.uppercased())  /  \(outfit.style.uppercased())").font(.system(size: 8, weight: .bold, design: .monospaced)).tracking(0.7).foregroundStyle(FitsPalette.accent)
                        Text("\(outfit.top) · \(outfit.bottom)").font(.system(size: 10)).foregroundStyle(FitsPalette.muted).lineLimit(1)
                    }
                    Spacer(minLength: 4)
                }
                .padding(11)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            Button {
                outfit.isFavorite.toggle()
                try? modelContext.save()
            } label: {
                Image(systemName: outfit.isFavorite ? "star.fill" : "star")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(outfit.isFavorite ? FitsPalette.accent : .white.opacity(0.35))
                    .frame(width: 42, height: 76)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(outfit.isFavorite ? "Usuń z ulubionych" : "Dodaj do ulubionych")
        }
        .background(FitsPalette.panel, in: RoundedRectangle(cornerRadius: 17))
    }

    private func metric(_ value: String, _ label: String) -> some View {
        VStack(spacing: 5) {
            Text(value).font(.system(size: 22, weight: .bold, design: .rounded)).foregroundStyle(.white)
            Text(label).font(.system(size: 8, weight: .bold, design: .monospaced)).foregroundStyle(FitsPalette.muted)
        }.frame(maxWidth: .infinity).padding(14).background(FitsPalette.panel, in: RoundedRectangle(cornerRadius: 14))
    }
}

private struct FitCreatorView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var name = ""
    @State private var character = "Jason"
    @State private var style = "Streetwear"
    @State private var top = "T-shirt"
    @State private var bottom = "Jeans"
    @State private var shoes = "Sneakers"
    @State private var accessory = "Brak"
    @State private var hairstyle = "Domyślna"
    @State private var notes = ""
    @State private var selectedPhoto: PhotosPickerItem?
    @State private var photoData: Data?
    let onSave: (FitOutfit) -> Void

    private let styles = ["Streetwear", "Elegancki", "Sportowy", "Wakacyjny", "Western", "Wieczorowy", "Casual"]
    var body: some View {
        NavigationStack {
            Form {
                Section("Podstawy") {
                    TextField("Nazwa stylizacji", text: $name)
                    Picker("Postać", selection: $character) { Text("Jason").tag("Jason"); Text("Lucia").tag("Lucia") }
                    Picker("Styl", selection: $style) { ForEach(styles, id: \.self) { Text($0) } }
                }
                Section("Elementy outfitu") {
                    field("Góra", value: $top, options: ["T-shirt", "Koszula", "Bluza", "Kurtka", "Top", "Sukienka"])
                    field("Dół", value: $bottom, options: ["Jeans", "Spodnie", "Szorty", "Spódnica"])
                    field("Buty", value: $shoes, options: ["Sneakers", "Buty eleganckie", "Botki", "Sandały", "Kowbojki"])
                    field("Dodatek", value: $accessory, options: ["Brak", "Zegarek", "Łańcuch", "Okulary", "Czapka", "Biżuteria"])
                    field("Fryzura", value: $hairstyle, options: ["Domyślna", "Krótka", "Długa", "Upięta", "Inna / do ustalenia"])
                }
                Section("Zdjęcie stylizacji") {
                    PhotosPicker(selection: $selectedPhoto, matching: .images, photoLibrary: .shared()) {
                        Label(photoData == nil ? "Wybierz zdjęcie z galerii" : "Zmień zdjęcie", systemImage: "photo")
                    }
                    if let data = photoData, let image = UIImage(data: data) {
                        Image(uiImage: image).resizable().scaledToFit().frame(maxHeight: 190).clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                }
                Section("Notatki") {
                    TextField("Kolory, inspiracja, lokalizacja sklepu…", text: $notes, axis: .vertical).lineLimit(3...5)
                }
                Section {
                    Label("To kreator koncepcji — nazwy elementów nie oznaczają jeszcze potwierdzonych przedmiotów dostępnych w grze.", systemImage: "info.circle")
                        .font(.footnote).foregroundStyle(.secondary)
                }
            }
            .onChange(of: selectedPhoto) { _, item in
                Task {
                    guard let data = try? await item?.loadTransferable(type: Data.self),
                          let source = UIImage(data: data) else { return }
                    let longestSide = max(source.size.width, source.size.height)
                    let scale = min(1, 1400 / max(longestSide, 1))
                    let targetSize = CGSize(width: source.size.width * scale, height: source.size.height * scale)
                    let renderer = UIGraphicsImageRenderer(size: targetSize)
                    let resized = renderer.image { _ in
                        source.draw(in: CGRect(origin: .zero, size: targetSize))
                    }
                    photoData = resized.jpegData(compressionQuality: 0.78)
                }
            }
            .navigationTitle("Kreator stylizacji")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Anuluj") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Zapisz") {
                        let outfit = FitOutfit(name: name.trimmingCharacters(in: .whitespacesAndNewlines), character: character, style: style, top: top, bottom: bottom, shoes: shoes, accessory: accessory, hairstyle: hairstyle, notes: notes, imageData: photoData)
                        onSave(outfit)
                        dismiss()
                    }.disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
    }

    private func field(_ title: String, value: Binding<String>, options: [String]) -> some View {
        Picker(title, selection: value) { ForEach(options, id: \.self) { Text($0) } }
    }
}

private struct FitDetailView: View {
    @Bindable var outfit: FitOutfit
    @Environment(\.dismiss) private var dismiss
    let onDelete: () -> Void
    let onDuplicate: () -> Void
    @State private var confirmingDelete = false
    @State private var selectedPhoto: PhotosPickerItem?

    var body: some View {
        NavigationStack {
            Form {
                Section("Zdjęcie stylizacji") {
                    if let data = outfit.imageData, let image = UIImage(data: data) {
                        Image(uiImage: image)
                            .resizable()
                            .scaledToFit()
                            .frame(maxWidth: .infinity)
                            .clipShape(RoundedRectangle(cornerRadius: 14))
                    }
                    PhotosPicker(selection: $selectedPhoto, matching: .images) {
                        Label(outfit.imageData == nil ? "Dodaj zdjęcie" : "Zmień zdjęcie", systemImage: "photo")
                    }
                    if outfit.imageData != nil {
                        Button("Usuń zdjęcie", role: .destructive) { outfit.imageData = nil }
                    }
                }
                Section("Podstawy") {
                    TextField("Nazwa stylizacji", text: $outfit.name)
                    Picker("Postać", selection: $outfit.character) {
                        Text("Jason").tag("Jason")
                        Text("Lucia").tag("Lucia")
                    }
                    TextField("Styl", text: $outfit.style)
                }
                Section("Elementy outfitu") {
                    TextField("Góra", text: $outfit.top)
                    TextField("Dół", text: $outfit.bottom)
                    TextField("Buty", text: $outfit.shoes)
                    TextField("Dodatek", text: $outfit.accessory)
                    TextField("Fryzura", text: $outfit.hairstyle)
                }
                Section("Notatki") {
                    TextField("Notatki do zestawu…", text: $outfit.notes, axis: .vertical)
                        .lineLimit(3...6)
                }
                Section {
                    Toggle("Ulubiona stylizacja", isOn: $outfit.isFavorite)
                    Label("Dane zapisane na tym iPhonie — działają offline.", systemImage: "iphone")
                    Button { onDuplicate() } label: {
                        Label("Duplikuj stylizację", systemImage: "plus.square.on.square")
                    }
                }
                Section {
                    Button("Usuń stylizację", role: .destructive) {
                        confirmingDelete = true
                    }
                }
            }
            .navigationTitle("Edytuj stylizację")
            .navigationBarTitleDisplayMode(.inline)
            .confirmationDialog("Usunąć tę stylizację?", isPresented: $confirmingDelete, titleVisibility: .visible) {
                Button("Usuń", role: .destructive) { onDelete() }
                Button("Anuluj", role: .cancel) {}
            }
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Gotowe") { dismiss() }
                }
            }
        }
        .onChange(of: selectedPhoto) { _, item in
            Task {
                guard let data = try? await item?.loadTransferable(type: Data.self),
                      let source = UIImage(data: data) else { return }
                let longestSide = max(source.size.width, source.size.height)
                let scale = min(1, 1400 / max(longestSide, 1))
                let targetSize = CGSize(width: source.size.width * scale, height: source.size.height * scale)
                let renderer = UIGraphicsImageRenderer(size: targetSize)
                let resized = renderer.image { _ in
                    source.draw(in: CGRect(origin: .zero, size: targetSize))
                }
                outfit.imageData = resized.jpegData(compressionQuality: 0.78)
            }
        }
    }
}
