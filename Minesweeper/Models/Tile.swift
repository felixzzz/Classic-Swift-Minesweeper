
import Foundation

struct Tile: Identifiable, Codable {
    let id = UUID()
    var isMine: Bool = false
    var isRevealed: Bool = false
    var isFlagged: Bool = false
    var adjacentMines: Int = 0
    
    enum CodingKeys: String, CodingKey {
        case isMine, isRevealed, isFlagged, adjacentMines
    }
}
