import SwiftUI

struct WaterWaveView: View {
    let progress: Double
    @State private var waveOffset: CGFloat = 0
    @State private var animate = false
    
    var body: some View {
        GeometryReader { geometry in
            let width = geometry.size.width
            let height = geometry.size.height
            let waterHeight = height * (1 - progress)
            
            ZStack {
                // First wave
                WavePath(offset: waveOffset, amplitude: 8, frequency: 1.5)
                    .fill(Color.blue.opacity(0.3))
                    .offset(y: waterHeight)
                
                // Second wave
                WavePath(offset: waveOffset + .pi, amplitude: 5, frequency: 2.0)
                    .fill(Color.cyan.opacity(0.2))
                    .offset(y: waterHeight + 5)
                
                // Bubbles
                ForEach(0..<6, id: \.self) { i in
                    Circle()
                        .fill(Color.white.opacity(0.4))
                        .frame(width: CGFloat.random(in: 4...10), height: CGFloat.random(in: 4...10))
                        .offset(
                            x: CGFloat.random(in: -width/3...width/3),
                            y: animate ? waterHeight - 30 : height + 10
                        )
                        .animation(
                            .easeInOut(duration: Double.random(in: 2...4))
                            .repeatForever(autoreverses: false)
                            .delay(Double.random(in: 0...2)),
                            value: animate
                        )
                }
            }
        }
        .onAppear {
            withAnimation(.linear(duration: 2).repeatForever(autoreverses: false)) {
                waveOffset = .pi * 2
            }
            animate = true
        }
    }
}

struct WavePath: Shape {
    var offset: CGFloat
    var amplitude: CGFloat
    var frequency: CGFloat
    
    var animatableData: CGFloat {
        get { offset }
        set { offset = newValue }
    }
    
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let width = rect.width
        let height = rect.height
        
        path.move(to: CGPoint(x: 0, y: height))
        
        for x in stride(from: 0, through: width, by: 1) {
            let relativeX = x / width
            let y = sin(relativeX * .pi * frequency + offset) * amplitude
            path.addLine(to: CGPoint(x: x, y: y))
        }
        
        path.addLine(to: CGPoint(x: width, y: height))
        path.closeSubpath()
        
        return path
    }
}