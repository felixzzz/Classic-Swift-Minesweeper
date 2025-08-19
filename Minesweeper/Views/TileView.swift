
import SwiftUI

struct TileView: View {
    var tile: Tile
    
    var body: some View {
        ZStack {
            Rectangle()
                .fill(tile.isRevealed ? Color.gray.opacity(0.4) : Color.gray)
                .frame(width: 30, height: 30)
                .border(Color.black, width: 1)
            
            if tile.isRevealed {
                if tile.isMine {
                    Text("💣")
                } else if tile.adjacentMines > 0 {
                    Text("\(tile.adjacentMines)")
                } else {
                    Text("")
                }
            } else if tile.isFlagged {
                Text("🚩")
            }
        }
    }
}
