import SwiftUI

struct HeaderView: View {
  @Binding var selectedTab: Int
  let titleText: String

  var body: some View {
    VStack {
      Text(titleText)
        .font(.largeTitle)
        .fontWeight(.black)
        .foregroundColor(.white)

      HStack(spacing: 10) {                        // challenge
        ForEach(Exercise.exercises.indices, id: \.self) { index in
          ZStack {
            if index == selectedTab {               // challenge
              Circle()
                .fill(.white)
                .opacity(0.20)
                .frame(width: 32, height: 32)
            }
            Circle()                                // challenge
              .fill(.white)
              .opacity(index == selectedTab ? 1.0 : 0.55)
              .frame(width: 16, height: 16)
          }
          .onTapGesture {
            selectedTab = index
          }
        }
      }
      .font(.title2)
    }
  }
}

struct HeaderView_Previews: PreviewProvider {
  static var previews: some View {
    HeaderView(selectedTab: .constant(0), titleText: "Squat")
      .previewLayout(.sizeThatFits)
  }
}
