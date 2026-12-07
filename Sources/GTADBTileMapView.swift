import SwiftUI

/// Native raster-tile renderer for the same GTADB map pyramid used by map.gtadb.org.
/// Only tiles intersecting the visible viewport are requested.
struct GTADBTileMapView: View {
    let viewport: CGSize
    let zoom: CGFloat
    let offset: CGSize
    let mapSide: CGFloat

    private struct Tile: Identifiable {
        let z: Int
        let x: Int
        let y: Int
        let size: CGFloat
        let origin: CGPoint
        var id: String { "\(z)-\(x)-\(y)" }
        var url: URL {
            URL(string: "https://maps.gtadb.org/tiles/6/day/\(z)/\(z),\(y),\(x).jpg")!
        }
    }

    private let ranges: [(x0: Int, y0: Int, x1: Int, y1: Int)] = [
        (0, 0, 2, 3),
        (1, 1, 5, 6),
        (2, 2, 10, 12),
        (4, 4, 20, 25),
        (8, 8, 41, 51),
        (17, 17, 83, 103),
        (34, 34, 167, 206)
    ]

    private var visibleTiles: [Tile] {
        guard viewport.width > 0, viewport.height > 0, mapSide > 0 else { return [] }

        // App zoom 1...64 maps directly to GTADB's zoom levels 0...6.
        let z = min(6, max(0, Int(ceil(log2(Double(max(1, zoom)))))))
        let tileSize = CGFloat(256.0 / pow(2.0, Double(z)))
        let center = CGPoint(x: viewport.width / 2, y: viewport.height / 2)
        let mapOrigin = CGPoint(x: center.x - mapSide / 2, y: center.y - mapSide / 2)

        let left = ((0 - center.x - offset.width) / zoom + center.x) - mapOrigin.x
        let right = ((viewport.width - center.x - offset.width) / zoom + center.x) - mapOrigin.x
        let top = ((0 - center.y - offset.height) / zoom + center.y) - mapOrigin.y
        let bottom = ((viewport.height - center.y - offset.height) / zoom + center.y) - mapOrigin.y

        let minX = max(0, min(mapSide, min(left, right)))
        let maxX = max(0, min(mapSide, max(left, right)))
        let minY = max(0, min(mapSide, min(top, bottom)))
        let maxY = max(0, min(mapSide, max(top, bottom)))
        guard maxX > minX, maxY > minY else { return [] }

        let minTileX = max(ranges[z].x0, Int(floor(Double((minX / mapSide * 1024) / tileSize))))
        let maxTileX = min(ranges[z].x1, Int(floor(Double((maxX / mapSide * 1024) / tileSize))))
        let minTileY = max(ranges[z].y0, Int(floor(Double((minY / mapSide * 1024) / tileSize))))
        let maxTileY = min(ranges[z].y1, Int(floor(Double((maxY / mapSide * 1024) / tileSize))))

        guard minTileX <= maxTileX, minTileY <= maxTileY else { return [] }

        return (minTileY...maxTileY).flatMap { y in
            (minTileX...maxTileX).map { x in
                let tileMapSize = (tileSize / 1024) * mapSide
                return Tile(
                    z: z,
                    x: x,
                    y: y,
                    size: tileMapSize,
                    origin: CGPoint(
                        x: CGFloat(x) * tileMapSize,
                        y: CGFloat(y) * tileMapSize
                    )
                )
            }
        }
    }

    var body: some View {
        ZStack(alignment: .topLeading) {
            Rectangle().fill(Color(red: 0.035, green: 0.055, blue: 0.085))
            ForEach(visibleTiles) { tile in
                AsyncImage(url: tile.url) { phase in
                    if let image = phase.image {
                        image.resizable().interpolation(.high)
                    } else {
                        Rectangle().fill(Color(red: 0.055, green: 0.075, blue: 0.10))
                    }
                }
                .frame(width: tile.size, height: tile.size)
                .position(
                    x: tile.origin.x + tile.size / 2,
                    y: tile.origin.y + tile.size / 2
                )
            }
        }
        .frame(width: mapSide, height: mapSide)
        .clipped()
        .accessibilityLabel("Interaktywna mapa Leonidy GTADB")
    }
}
