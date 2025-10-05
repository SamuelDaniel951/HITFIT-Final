import SwiftUI

struct CountdownView: View {
  let date: Date
  @Binding var timeRemaining: Int
  let size: Double

  var body: some View {
    Text("\(timeRemaining)")
      .font(.system(size: size, design: .rounded))
      .padding()
      // updated for new ios

      .onChange(of: date) { _, _ in
        timeRemaining -= 1
      }
  }
}

struct TimerView: View {
  @State private var timeRemaining: Int = 3
  @Binding var timerDone: Bool
  let size: Double

  var body: some View {
    TimelineView(
      .animation(
        minimumInterval: 1.0,
        paused: timeRemaining <= 0)
    ) { context in
      CountdownView(
        date: context.date,
        timeRemaining: $timeRemaining,
        size: size
      )
    }
    // updated for new ios
    .onChange(of: timeRemaining) { _, newValue in
      if newValue < 1 {
        timerDone = true
      }
    }
  }
}

struct TimerView_Previews: PreviewProvider {
  static var previews: some View {
    TimerView(timerDone: .constant(false), size: 90)
  }
}
