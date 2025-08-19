
import Foundation

struct GameBoard: Codable {
    let rows: Int
    let columns: Int
    var tiles: [[Tile]]

    init(rows: Int, columns: Int) {
        self.rows = rows
        self.columns = columns
        self.tiles = Array(repeating: Array(repeating: Tile(), count: columns), count: rows)
    }
}
