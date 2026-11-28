import SwiftUI

struct CourtView: View {
    var title: String
    var playerPositions: [(number: String, x: CGFloat, y: CGFloat, label: String)]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.headline)
            
            GeometryReader { geo in
                let w = geo.size.width
                let h = geo.size.height
                
                ZStack {
                    // Campo Regolamentare FIBA International (Sfondo bianco pulito, linee nere ufficiali)
                    Image("FIBACourt")
                        .resizable()
                        .renderingMode(.original)
                        .aspectRatio(contentMode: .fill)
                        .frame(width: w, height: h)
                        .clipped()
                        .background(Color.white)
                        .overlay(
                            RoundedRectangle(cornerRadius: 10)
                                .stroke(Color.black.opacity(0.8), lineWidth: 1.5)
                        )
                    
                    // Giocatrici ad altissimo contrasto (Rosso Cremisi vivo con bordo bianco)
                    ForEach(0..<playerPositions.count, id: \.self) { i in
                        let pos = playerPositions[i]
                        ZStack {
                            Circle()
                                .fill(Color.white)
                                .frame(width: 30, height: 30)
                                .shadow(color: .black.opacity(0.35), radius: 2)
                            
                            Circle()
                                .fill(LinearGradient(colors: [Color(red: 0.92, green: 0.14, blue: 0.20), Color(red: 0.76, green: 0.08, blue: 0.12)], startPoint: .topLeading, endPoint: .bottomTrailing))
                                .frame(width: 26, height: 26)
                            
                            Text(pos.number)
                                .font(.system(size: 13, weight: .heavy))
                                .foregroundColor(.white)
                        }
                        .position(x: w * pos.x, y: h * pos.y)
                    }
                }
            }
            .frame(height: 250)
            .cornerRadius(10)
        }
    }
}
