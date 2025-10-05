import SwiftUI

struct ExerciseView: View {
    @EnvironmentObject var history: HistoryStore    // stor workout history
    @State private var showHistory = false           // Controls the HistoryView
    @State private var showSuccess = false           // display succes view
    @State private var timerDone = false             // wait for timer
    @State private var showTimer = false             // Toggles the visibility of the countdown timer during an exercise.
    @Binding var selectedTab: Int
  let index: Int

  var exercise: Exercise {
    Exercise.exercises[index]
  }
  var lastExercise: Bool {
    index + 1 == Exercise.exercises.count
  }
  // styled bottom to start exercise
  var startButton: some View {
    RaisedButton(buttonText: "Start Exercise") {
      showTimer.toggle()
    }
  }
  //this ends the exercise and sends the the data to history
  var doneButton: some View {
    Button("Done") {
      history.addDoneExercise(Exercise.exercises[index].exerciseName)
      timerDone = false
      showTimer.toggle()
      if lastExercise {
        showSuccess.toggle()
      } else {
        selectedTab += 1
      }
    }
  }
  // geometryReader to adjust for screen size
  //
  var body: some View {
    GeometryReader { geometry in
      VStack(spacing: 0) {
          //DISPLAY EXERCISE NAME
        HeaderView(
          selectedTab: $selectedTab,
          titleText: Exercise.exercises[index].exerciseName)
          .padding(.bottom)
        Spacer()
        ContainerView {
            //SHOW DEMO VIDEO
            //SET SCALE TO 35%
          VStack {
            VideoPlayerView(videoName: exercise.videoName)
              .frame(height: geometry.size.height * 0.35)
              .padding(20)
              //START AND DONE BUTTONS
            HStack(spacing: 150) {
              startButton
              doneButton
                .disabled(!timerDone)
                .sheet(isPresented: $showSuccess) {
                  SuccessView(selectedTab: $selectedTab)
                    .presentationDetents([.medium, .large])
                }
            }
            .font(.title3)
            .padding()
              //SHOW TIMER WHEN STARTING EXERCISE
            if showTimer {
              TimerView(
                timerDone: $timerDone,
                size: geometry.size.height * 0.07)
            }
            Spacer()
            RatingView(exerciseIndex: index)
              .padding()
            historyButton
              .sheet(isPresented: $showHistory) {
                HistoryView(showHistory: $showHistory)
              }
              .padding(.bottom)
          }
        }
        .frame(height: geometry.size.height * 0.8)
      }
    }
  }
  //HISTORY BUTTON
  var historyButton: some View {
    Button(
      action: {
        showHistory = true
      }, label: {
        Text("History")
          .fontWeight(.bold)
          .padding([.leading, .trailing], 5)
      })
      .padding(.bottom, 10)
      .buttonStyle(EmbossedButtonStyle())
  }
}

struct ExerciseView_Previews: PreviewProvider {
  static var previews: some View {
    ExerciseView(selectedTab: .constant(0), index: 0)
      .environmentObject(HistoryStore())
  }
}
