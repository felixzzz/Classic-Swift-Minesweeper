
import SwiftUI

struct GameView: View {
    @StateObject private var viewModel = GameViewModel()
    @State private var selectedDifficulty: GameViewModel.Difficulty = .beginner

    var body: some View {
        VStack {
            Text("Minesweeper")
                .font(.largeTitle)
                .fontWeight(.bold)
            
            HeaderView(viewModel: viewModel)
            
            Picker("Difficulty", selection: $selectedDifficulty) {
                Text("Beginner").tag(GameViewModel.Difficulty.beginner)
                Text("Intermediate").tag(GameViewModel.Difficulty.intermediate)
                Text("Expert").tag(GameViewModel.Difficulty.expert)
            }
            .pickerStyle(SegmentedPickerStyle())
            .padding()
            .onChange(of: selectedDifficulty) { newDifficulty in
                viewModel.newGame(difficulty: newDifficulty)
            }
            
            ScrollView([.horizontal, .vertical]) {
                VStack(spacing: 1) {
                    ForEach(0..<viewModel.gameBoard.rows, id: \.self) { row in
                        HStack(spacing: 1) {
                            ForEach(0..<viewModel.gameBoard.columns, id: \.self) { col in
                                TileView(tile: viewModel.gameBoard.tiles[row][col])
                                    .onTapGesture {
                                        viewModel.revealTile(row: row, col: col)
                                    }
                                    .onLongPressGesture {
                                        viewModel.toggleFlag(row: row, col: col)
                                    }
                            }
                        }
                    }
                }
                .background(Color.black)
            }
            
            Spacer()
        }
        .padding()
    }
}

struct GameView_Previews: PreviewProvider {
    static var previews: some View {
        GameView()
    }
}
