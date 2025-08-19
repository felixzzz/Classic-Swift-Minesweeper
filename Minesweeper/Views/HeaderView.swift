
import SwiftUI

struct HeaderView: View {
    @ObservedObject var viewModel: GameViewModel

    var body: some View {
        HStack {
            VStack {
                Text("Flags")
                Text(String(format: "%03d", viewModel.flagsRemaining))
                    .font(.system(.title, design: .monospaced))
                    .fontWeight(.bold)
            }

            Spacer()

            Button(action: {
                viewModel.newGame(difficulty: viewModel.difficulty)
            }) {
                Text(viewModel.gameState == .lost ? "☹️" : (viewModel.gameState == .won ? "😎" : "🙂"))
                    .font(.largeTitle)
            }

            Spacer()

            VStack {
                Text("Time")
                Text(String(format: "%03d", Int(viewModel.elapsedTime)))
                    .font(.system(.title, design: .monospaced))
                    .fontWeight(.bold)
            }
        }
        .padding()
    }
}
