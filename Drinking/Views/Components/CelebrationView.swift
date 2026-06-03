import SwiftUI

struct CelebrationView: View {
    @State private var particles: [Particle] = []
    @State private var showText = false
    
    struct Particle: Identifiable {
        let id = UUID()
        var x: CGFloat
        var y: CGFloat
        var size: CGFloat
        var color: Color
        var opacity: Double
        var speed: Double
        var delay: Double
    }
    
    var body: some View {
        ZStack {
            // Confetti particles
            ForEach(particles) { particle in
                ConfettiPiece(
                    color: particle.color,
                    size: particle.size
                )
                .position(x: particle.x, y: particle.y)
                .opacity(particle.opacity)
            }
            
            // Celebration text
            if showText {
                VStack(spacing: 12) {
                    Text("🎉")
                        .font(.system(size: 60))
                    
                    Text("太棒了！")
                        .font(.system(size: 36, weight: .bold, design: .rounded))
                        .foregroundColor(.blue)
                    
                    Text("今日饮水目标已达成！")
                        .font(.title3)
                        .foregroundColor(.secondary)
                    
                    Text("继续保持健康饮水习惯 💧")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                .padding(32)
                .background(.ultraThinMaterial)
                .cornerRadius(24)
                .shadow(color: .blue.opacity(0.2), radius: 20, y: 10)
                .transition(.scale.combined(with: .opacity))
            }
        }
        .onAppear {
            createParticles()
            
            withAnimation(.spring(response: 0.6, dampingFraction: 0.7).delay(0.3)) {
                showText = true
            }
            
            // Animate particles
            for i in particles.indices {
                withAnimation(
                    .easeOut(duration: particles[i].speed)
                    .delay(particles[i].delay)
                ) {
                    particles[i].y = -200
                    particles[i].x += CGFloat.random(in: -100...100)
                    particles[i].opacity = 0
                }
            }
        }
    }
    
    private func createParticles() {
        let colors: [Color] = [.red, .blue, .green, .yellow, .orange, .purple, .cyan, .pink]
        let screenWidth = UIScreen.main.bounds.width
        let screenHeight = UIScreen.main.bounds.height
        
        particles = (0..<40).map { _ in
            Particle(
                x: CGFloat.random(in: 0...screenWidth),
                y: CGFloat.random(in: screenHeight * 0.3...screenHeight * 0.8),
                size: CGFloat.random(in: 8...16),
                color: colors.randomElement()!,
                opacity: 1.0,
                speed: Double.random(in: 1.5...3.0),
                delay: Double.random(in: 0...0.5)
            )
        }
    }
}

struct ConfettiPiece: View {
    let color: Color
    let size: CGFloat
    @State private var rotation: Double = 0
    
    var body: some View {
        RoundedRectangle(cornerRadius: size / 4)
            .fill(color)
            .frame(width: size, height: size * 0.6)
            .rotationEffect(.degrees(rotation))
            .onAppear {
                withAnimation(.linear(duration: 2).repeatForever(autoreverses: false)) {
                    rotation = 360
                }
            }
    }
}

// MARK: - Bubble Animation
struct BubbleAnimationView: View {
    @State private var bubbles: [Bubble] = []
    
    struct Bubble: Identifiable {
        let id = UUID()
        var x: CGFloat
        var y: CGFloat
        var size: CGFloat
        var opacity: Double
        var speed: Double
    }
    
    var body: some View {
        GeometryReader { geometry in
            ForEach(bubbles) { bubble in
                Circle()
                    .stroke(Color.blue.opacity(0.3), lineWidth: 1)
                    .frame(width: bubble.size, height: bubble.size)
                    .position(x: bubble.x, y: bubble.y)
                    .opacity(bubble.opacity)
            }
        }
        .onAppear {
            createBubbles()
            animateBubbles()
        }
    }
    
    private func createBubbles() {
        let width = UIScreen.main.bounds.width
        let height = UIScreen.main.bounds.height
        
        bubbles = (0..<15).map { _ in
            Bubble(
                x: CGFloat.random(in: 0...width),
                y: height,
                size: CGFloat.random(in: 10...30),
                opacity: Double.random(in: 0.3...0.7),
                speed: Double.random(in: 3...6)
            )
        }
    }
    
    private func animateBubbles() {
        for i in bubbles.indices {
            withAnimation(
                .easeInOut(duration: bubbles[i].speed)
                .repeatForever(autoreverses: false)
                .delay(Double.random(in: 0...2))
            ) {
                bubbles[i].y = -50
                bubbles[i].x += CGFloat.random(in: -30...30)
            }
        }
    }
}

// MARK: - Water Drop Animation
struct WaterDropAnimationView: View {
    @State private var scale: CGFloat = 0.5
    @State private var opacity: Double = 0
    @State private var yOffset: CGFloat = 20
    
    var body: some View {
        Image(systemName: "drop.fill")
            .font(.system(size: 40))
            .foregroundColor(.blue)
            .scaleEffect(scale)
            .opacity(opacity)
            .offset(y: yOffset)
            .onAppear {
                withAnimation(.spring(response: 0.5, dampingFraction: 0.6)) {
                    scale = 1.0
                    opacity = 1.0
                    yOffset = 0
                }
                
                withAnimation(.easeOut(duration: 0.3).delay(0.3)) {
                    opacity = 0
                    scale = 1.5
                    yOffset = -20
                }
            }
    }
}

// MARK: - Ripple Effect
struct RippleEffectView: View {
    let color: Color
    @State private var ripples: [Ripple] = []
    
    struct Ripple: Identifiable {
        let id = UUID()
        var scale: CGFloat = 0
        var opacity: Double = 1
    }
    
    var body: some View {
        ZStack {
            ForEach(ripples) { ripple in
                Circle()
                    .stroke(color.opacity(ripple.opacity), lineWidth: 2)
                    .scaleEffect(ripple.scale)
            }
        }
        .onAppear {
            for i in 0..<3 {
                var ripple = Ripple()
                ripples.append(ripple)
                
                let index = ripples.count - 1
                withAnimation(.easeOut(duration: 1.5).delay(Double(i) * 0.3)) {
                    ripples[index].scale = 3.0
                    ripples[index].opacity = 0
                }
            }
        }
    }
}

// MARK: - Achievement Unlock Animation
struct AchievementUnlockView: View {
    let achievementType: AchievementType
    @State private var showBadge = false
    @State private var showText = false
    @State private var rotation: Double = -10
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        ZStack {
            Color.black.opacity(0.4)
                .ignoresSafeArea()
                .onTapGesture { dismiss() }
            
            VStack(spacing: 20) {
                // Stars
                if showBadge {
                    Image(systemName: "star.fill")
                        .font(.system(size: 20))
                        .foregroundColor(.yellow)
                        .rotationEffect(.degrees(rotation))
                        .offset(x: -40, y: -10)
                    
                    Image(systemName: "star.fill")
                        .font(.system(size: 16))
                        .foregroundColor(.yellow)
                        .rotationEffect(.degrees(-rotation))
                        .offset(x: 40, y: -15)
                }
                
                // Badge
                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [Color(hex: achievementType.color).opacity(0.3), Color(hex: achievementType.color).opacity(0.1)],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                        .frame(width: 120, height: 120)
                    
                    Image(systemName: achievementType.icon)
                        .font(.system(size: 50))
                        .foregroundColor(Color(hex: achievementType.color))
                }
                .scaleEffect(showBadge ? 1.0 : 0.1)
                .animation(.spring(response: 0.6, dampingFraction: 0.6), value: showBadge)
                
                // Text
                if showText {
                    VStack(spacing: 8) {
                        Text("🏆 成就解锁！")
                            .font(.title2)
                            .fontWeight(.bold)
                        
                        Text(achievementType.rawValue)
                            .font(.title3)
                            .fontWeight(.semibold)
                            .foregroundColor(Color(hex: achievementType.color))
                        
                        Text(achievementType.description)
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                }
                
                // Dismiss button
                if showText {
                    Button("太棒了！") {
                        dismiss()
                    }
                    .fontWeight(.semibold)
                    .foregroundColor(.white)
                    .padding(.horizontal, 40)
                    .padding(.vertical, 12)
                    .background(Color(hex: achievementType.color))
                    .cornerRadius(25)
                    .transition(.opacity)
                }
            }
            .padding(40)
            .background(.ultraThinMaterial)
            .cornerRadius(30)
            .shadow(color: .black.opacity(0.2), radius: 20, y: 10)
            .padding(40)
        }
        .onAppear {
            withAnimation(.spring(response: 0.6, dampingFraction: 0.6).delay(0.1)) {
                showBadge = true
            }
            
            withAnimation(.easeOut(duration: 0.5).delay(0.5)) {
                showText = true
            }
            
            withAnimation(.easeInOut(duration: 0.5).repeatForever(autoreverses: true)) {
                rotation = 10
            }
        }
    }
}