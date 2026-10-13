import SwiftUI

struct ContentView: View {
    var body: some View {
        ZStack {
            Color(red: 25/255, green: 18/255, blue: 17/255)
                .ignoresSafeArea()
            
            Text("PesoCoach")
                .foregroundStyle(.white)
        }
    }
}

#Preview {
    ContentView()
}
