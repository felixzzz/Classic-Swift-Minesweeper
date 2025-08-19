
import Foundation

struct GameStateCodable: Codable {
    let gameBoard: GameBoard
    let gameState: GameState
    let elapsedTime: TimeInterval
    let flagsRemaining: Int
    let difficulty: GameViewModel.Difficulty
}

extension GameViewModel.Difficulty: Codable {}

extension GameState: Codable {}
