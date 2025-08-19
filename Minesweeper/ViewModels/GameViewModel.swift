
import Foundation
import Combine

class GameViewModel: ObservableObject {
    
    enum Difficulty {
        case beginner
        case intermediate
        case expert
        
        var properties: (rows: Int, cols: Int, mineCount: Int) {
            switch self {
            case .beginner:
                return (9, 9, 10)
            case .intermediate:
                return (16, 16, 40)
            case .expert:
                return (16, 30, 99)
            }
        }
    }
    
    @Published var gameBoard: GameBoard
    @Published var gameState: GameState = .playing
    @Published var elapsedTime: TimeInterval = 0
    @Published var flagsRemaining: Int
    
    @Published var difficulty: Difficulty = .beginner
    private var timer: AnyCancellable?

    private var cancellables = Set<AnyCancellable>()

    init() {
        let props = difficulty.properties
        self.gameBoard = GameBoard(rows: props.rows, columns: props.cols)
        self.flagsRemaining = props.mineCount
        
        if !loadGame() {
            newGame(difficulty: .beginner)
        }
        
        $gameState
            .sink { [weak self] _ in self?.saveGame() }
            .store(in: &cancellables)
    }
    
    func newGame(difficulty: Difficulty) {
        self.difficulty = difficulty
        let props = difficulty.properties
        self.gameBoard = GameBoard(rows: props.rows, columns: props.cols)
        self.flagsRemaining = props.mineCount
        self.gameState = .playing
        self.elapsedTime = 0
        stopTimer()
        placeMines()
        calculateAdjacentMines()
        startTimer()
    }
    
    private func placeMines() {
        let props = difficulty.properties
        var minesToPlace = props.mineCount
        
        while minesToPlace > 0 {
            let row = Int.random(in: 0..<props.rows)
            let col = Int.random(in: 0..<props.cols)
            
            if !gameBoard.tiles[row][col].isMine {
                gameBoard.tiles[row][col].isMine = true
                minesToPlace -= 1
            }
        }
    }
    
    private func calculateAdjacentMines() {
        let props = difficulty.properties
        for r in 0..<props.rows {
            for c in 0..<props.cols {
                if gameBoard.tiles[r][c].isMine {
                    continue
                }
                var count = 0
                for i in -1...1 {
                    for j in -1...1 {
                        let newRow = r + i
                        let newCol = c + j
                        if newRow >= 0 && newRow < props.rows && newCol >= 0 && newCol < props.cols && gameBoard.tiles[newRow][newCol].isMine {
                            count += 1
                        }
                    }
                }
                gameBoard.tiles[r][c].adjacentMines = count
            }
        }
    }
    
    func revealTile(row: Int, col: Int) {
        guard gameState == .playing else { return }
        guard !gameBoard.tiles[row][col].isRevealed else { return }
        guard !gameBoard.tiles[row][col].isFlagged else { return }

        gameBoard.tiles[row][col].isRevealed = true

        if gameBoard.tiles[row][col].isMine {
            gameState = .lost
            stopTimer()
            revealAllMines()
        } else if gameBoard.tiles[row][col].adjacentMines == 0 {
            // Cascade reveal for empty tiles
            for i in -1...1 {
                for j in -1...1 {
                    let newRow = row + i
                    let newCol = col + j
                    if newRow >= 0 && newRow < difficulty.properties.rows && newCol >= 0 && newCol < difficulty.properties.cols {
                        revealTile(row: newRow, col: newCol)
                    }
                }
            }
        }
        checkWinCondition()
    }

    func toggleFlag(row: Int, col: Int) {
        guard gameState == .playing else { return }
        guard !gameBoard.tiles[row][col].isRevealed else { return }

        if gameBoard.tiles[row][col].isFlagged {
            gameBoard.tiles[row][col].isFlagged = false
            flagsRemaining += 1
        } else {
            if flagsRemaining > 0 {
                gameBoard.tiles[row][col].isFlagged = true
                flagsRemaining -= 1
            }
        }
    }

    private func revealAllMines() {
        for r in 0..<difficulty.properties.rows {
            for c in 0..<difficulty.properties.cols {
                if gameBoard.tiles[r][c].isMine {
                    gameBoard.tiles[r][c].isRevealed = true
                }
            }
        }
    }

    private func checkWinCondition() {
        let props = difficulty.properties
        var revealedCount = 0
        for r in 0..<props.rows {
            for c in 0..<props.cols {
                if gameBoard.tiles[r][c].isRevealed {
                    revealedCount += 1
                }
            }
        }

        if revealedCount == (props.rows * props.cols) - props.mineCount {
            gameState = .won
            stopTimer()
        }
    }
    
    private func startTimer() {
        timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect().sink { _ in
            self.elapsedTime += 1
        }
    }
    
    private func stopTimer() {
        timer?.cancel()
    }
    
    // MARK: - Persistence
    private var saveURL: URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0].appendingPathComponent("minesweeper_save.json")
    }
    
    private func saveGame() {
        let state = GameStateCodable(gameBoard: gameBoard, gameState: gameState, elapsedTime: elapsedTime, flagsRemaining: flagsRemaining, difficulty: difficulty)
        do {
            let data = try JSONEncoder().encode(state)
            try data.write(to: saveURL)
        } catch {
            print("Error saving game: \(error)")
        }
    }
    
    private func loadGame() -> Bool {
        do {
            let data = try Data(contentsOf: saveURL)
            let state = try JSONDecoder().decode(GameStateCodable.self, from: data)
            
            self.gameBoard = state.gameBoard
            self.gameState = state.gameState
            self.elapsedTime = state.elapsedTime
            self.flagsRemaining = state.flagsRemaining
            self.difficulty = state.difficulty
            
            if gameState == .playing {
                startTimer()
            }
            
            return true
        } catch {
            print("No saved game found or failed to load: \(error)")
            return false
        }
    }
}
