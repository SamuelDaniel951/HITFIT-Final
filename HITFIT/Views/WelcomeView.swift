//
//  WelcomeView.swift
//  HITFIT
//

import SwiftUI
import Charts // challenge add charts

struct WelcomeView: View {
  // State for presenting history sheet
  @State private var showHistory = false
  @State private var showReports = false // challenge

  // Selected tab binding from parent
  @Binding var selectedTab: Int

  // Get Started button as a reusable view
  var getStartedButton: some View {
    RaisedButton(buttonText: "Get Started") {
      selectedTab = 0
    }
    .padding()
  }

  // history button preserved
  var historyButton: some View {
    Button(
      action: { showHistory = true },
      label: {
        Text("History")
          .fontWeight(.bold)
          .padding([.leading, .trailing], 5)
      }
    )
    .padding(.bottom, 10)
    .buttonStyle(EmbossedButtonStyle())
  }

  // challenge Reports button
  var reportsButton: some View {
    Button(
      action: { showReports = true },
      label: {
        Text("Reports")
          .fontWeight(.bold)
          .padding([.leading, .trailing], 5)
      }
    )
    .padding(.bottom, 10)
    .buttonStyle(EmbossedButtonStyle())
  }

  var body: some View {
    GeometryReader { geometry in
      VStack {
        HeaderView(
          selectedTab: $selectedTab,
          titleText: "Welcome"
        )
        // 20% height (replaced by Spacer/explicit frame below)
        Spacer()

        // container view
        ContainerView {
          ViewThatFits {
            VStack {
              WelcomeView.images
              WelcomeView.welcomeText
              getStartedButton
              Spacer()
              // challenge: place History and Reports side-by-side
              HStack(spacing: 12) {
                historyButton
                reportsButton // challenge
              }
            }
            VStack {
              WelcomeView.welcomeText
              getStartedButton
              Spacer()
              HStack(spacing: 12) {
                historyButton
                reportsButton // challenge
              }
            }
          }
        }
        // 80% height (now driven by explicit frame using GeometryReader)
        .frame(height: geometry.size.height * 0.8)
      }
      .sheet(isPresented: $showHistory) {
        HistoryView(showHistory: $showHistory)

      }
    
      //botton placing
      
      // challenge: present the reports modal
      .sheet(isPresented: $showReports) {
        ReportsSheet() // challenge
      }
        
    }
  }
}

// challenge: Modal sheet with a Toggle to switch Bar <-> Line charts
private struct ReportsSheet: View {
  @State private var showBarChart = true // challenge
  var body: some View {
    VStack(spacing: 16) {
      Text("Weekly Reports")
        .font(.title2)
        .fontWeight(.semibold)

      Toggle("Bar Chart", isOn: $showBarChart) // challenge
        .toggleStyle(SwitchToggleStyle())
        .padding(.horizontal)

      if showBarChart {
        // Integrate the existing bar chart view
        BarChartWeekView()
      } else {
        // Simple line chart alternative for last week
        LineChartWeekView()
      }
    }
    .padding()
    
  }
}

// challenge: A minimal line chart for the past week
private struct LineChartWeekView: View {
  @EnvironmentObject var history: HistoryStore
  @State private var weekData: [ExerciseDay] = []

  var body: some View {
    Chart(weekData) { day in
      ForEach(Exercise.names, id: \.self) { name in
        LineMark(
          x: .value("Date", day.date, unit: .day),
          y: .value("Total Count", day.countExercise(exercise: name))
        )
        .foregroundStyle(by: .value("Exercise", name))
        PointMark(
          x: .value("Date", day.date, unit: .day),
          y: .value("Total Count", day.countExercise(exercise: name))
        )
        .foregroundStyle(by: .value("Exercise", name))
      }
    }
    .padding()
    .onAppear {
      // mirror BarChartWeekView's data window
      let firstDate = history.exerciseDays.first?.date ?? Date()
      let dates = firstDate.previousSevenDays
      weekData = dates.map { date in
        history.exerciseDays.first(where: { $0.date.isSameDay(as: date) })
        ?? ExerciseDay(date: date)
      }
    }
  }
}

struct WelcomeView_Previews: PreviewProvider {
  static var previews: some View {
    // preserves original preview intent
    WelcomeView(selectedTab: .constant(9))
      .environmentObject(HistoryStore(preview: true)) // needed for charts previews
  }
}
