import SwiftUI

struct StoryPage: Identifiable {
    let id = UUID()
    let title: String
    let text: String
    let emoji: String
    let color: Color
}

struct ContentView: View {
    @State private var pageIndex = 0
    @State private var showText = false
    @State private var dragOffset = CGSize.zero
    @State private var scaleAmount: CGFloat = 1.0
    @State private var rotationAngle: Angle = .zero
    @State private var starIsExpanded = false
    @State private var isDarkMode = true
    @State private var secretUnlocked = false
    
    @Namespace private var magicStarNamespace
    
    let pages: [StoryPage] = [
        StoryPage(
            title: "A Star Goes Missing",
            text: "One quiet night, Luna noticed that the brightest star had disappeared from the sky.",
            emoji: "🌙",
            color: .purple
        ),
        StoryPage(
            title: "The Search Begins",
            text: "Luna followed a trail of glowing dust through the clouds.",
            emoji: "✨",
            color: .blue
        ),
        StoryPage(
            title: "The Star Returns",
            text: "With one final wish, Luna helped the lost star return home.",
            emoji: "⭐️",
            color: .orange
        )
    ]
    
    let gridColumns = [
        GridItem(.flexible()),
        GridItem(.flexible()),
        GridItem(.flexible())
    ]
    
    var textColor: Color {
        isDarkMode ? .white : .black
    }
    
    var cardBackground: Color {
        isDarkMode ? .white.opacity(0.18) : .white.opacity(0.55)
    }
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                LinearGradient(
                    colors: isDarkMode
                    ? [pages[pageIndex].color.opacity(0.7), .black]
                    : [pages[pageIndex].color.opacity(0.35), .white],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()
                .animation(.easeInOut(duration: 0.5), value: pageIndex)
                .animation(.easeInOut(duration: 0.6), value: isDarkMode)
                
                VStack(spacing: 20) {
                    Text("The Lost Star")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                        .foregroundStyle(textColor)
                        .padding(.top, 30)
                    
                    themeToggle
                    
                    Spacer()
                    
                    storyCard(geometry: geometry)
                        .id(pageIndex)
                        .transition(.asymmetric(
                            insertion: .move(edge: .trailing).combined(with: .opacity),
                            removal: .scale.combined(with: .opacity)
                        ))
                    
                    Spacer()
                    
                    pageGrid
                    
                    navigationButtons
                }
            }
        }
    }
    
    var themeToggle: some View {
        HStack {
            Text(isDarkMode ? "Dark Mode" : "Light Mode")
                .font(.headline)
                .foregroundStyle(textColor)
            
            Toggle("", isOn: $isDarkMode)
                .labelsHidden()
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 8)
        .background(cardBackground)
        .clipShape(Capsule())
    }
    
    func storyCard(geometry: GeometryProxy) -> some View {
        VStack(spacing: 13) {
            Text(pages[pageIndex].emoji)
                .font(.system(size: min(geometry.size.width, geometry.size.height) * 0.18))
                .frame(width: 180, height: 120)
                .contentShape(Rectangle())
                .scaleEffect((showText ? 1.15 : 1.0) * scaleAmount)
                .rotationEffect(rotationAngle)
                .offset(dragOffset)
                .gesture(
                    DragGesture()
                        .onChanged { value in
                            dragOffset = value.translation
                        }
                        .onEnded { _ in
                            withAnimation(.spring(response: 0.4, dampingFraction: 0.5)) {
                                dragOffset = .zero
                            }
                        }
                )
                .simultaneousGesture(
                    MagnificationGesture()
                        .onChanged { value in
                            scaleAmount = value
                        }
                        .onEnded { _ in
                            withAnimation(.spring(response: 0.4, dampingFraction: 0.5)) {
                                scaleAmount = 1.0
                            }
                        }
                )
                .simultaneousGesture(
                    RotationGesture()
                        .onChanged { value in
                            rotationAngle = value
                        }
                        .onEnded { _ in
                            withAnimation(.spring(response: 0.4, dampingFraction: 0.5)) {
                                rotationAngle = .zero
                            }
                        }
                )
                .animation(.spring(response: 0.4, dampingFraction: 0.5), value: showText)
            
            magicStar
            
            secretComet
            
            Text(pages[pageIndex].title)
                .font(.title)
                .fontWeight(.semibold)
                .foregroundStyle(textColor)
            
            if showText {
                Text(pages[pageIndex].text)
                    .font(.title3)
                    .multilineTextAlignment(.center)
                    .foregroundStyle(textColor)
                    .padding(.horizontal)
                    .transition(.opacity.combined(with: .scale))
            } else {
                Text("Tap the story card to reveal text. Drag, pinch, or rotate the emoji.")
                    .font(.headline)
                    .multilineTextAlignment(.center)
                    .foregroundStyle(textColor.opacity(0.8))
                    .padding(.horizontal)
            }
        }
        .frame(width: geometry.size.width * 0.85, height: geometry.size.height * 0.54)
        .background(cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 30))
        .shadow(radius: 10)
        .onTapGesture {
            withAnimation {
                showText.toggle()
            }
        }
    }
    
    var magicStar: some View {
        VStack(spacing: 4) {
            if starIsExpanded {
                Text("⭐️")
                    .font(.system(size: 60))
                    .matchedGeometryEffect(id: "magicStar", in: magicStarNamespace)
                    .frame(width: 100, height: 75)
                    .background(cardBackground)
                    .clipShape(Circle())
            } else {
                Text("⭐️")
                    .font(.system(size: 28))
                    .matchedGeometryEffect(id: "magicStar", in: magicStarNamespace)
                    .frame(width: 55, height: 40)
                    .background(cardBackground)
                    .clipShape(Circle())
            }
            
            Text("Tap the star")
                .font(.caption)
                .foregroundStyle(textColor.opacity(0.8))
        }
        .onTapGesture {
            withAnimation(.spring(response: 0.45, dampingFraction: 0.55)) {
                starIsExpanded.toggle()
            }
        }
    }
    
    var secretComet: some View {
        VStack(spacing: 4) {
            Text(secretUnlocked ? "🌈" : "☄️")
                .font(.system(size: secretUnlocked ? 38 : 30))
                .scaleEffect(secretUnlocked ? 1.2 : 1.0)
                .gesture(
                    LongPressGesture(minimumDuration: 0.4)
                        .sequenced(before: DragGesture(minimumDistance: 30))
                        .onEnded { value in
                            switch value {
                            case .second(true, let dragValue):
                                if let dragValue = dragValue,
                                   abs(dragValue.translation.width) > 30 {
                                    var transaction = Transaction(animation: .spring(response: 0.5, dampingFraction: 0.45))
                                    transaction.disablesAnimations = false
                                    
                                    withTransaction(transaction) {
                                        secretUnlocked.toggle()
                                    }
                                }
                            default:
                                break
                            }
                        }
                )
            
            Text(secretUnlocked ? "Secret rainbow unlocked!" : "Long press, then swipe the comet")
                .font(.caption)
                .foregroundStyle(textColor.opacity(0.8))
        }
    }
    
    var pageGrid: some View {
        LazyVGrid(columns: gridColumns, spacing: 12) {
            ForEach(pages.indices, id: \.self) { index in
                VStack {
                    Text(pages[index].emoji)
                        .font(.title)
                    
                    Text("Page \(index + 1)")
                        .font(.caption)
                        .fontWeight(.bold)
                }
                .foregroundStyle(textColor)
                .frame(maxWidth: .infinity)
                .padding()
                .background(pageIndex == index ? cardBackground.opacity(1.0) : cardBackground.opacity(0.55))
                .clipShape(RoundedRectangle(cornerRadius: 18))
                .onTapGesture {
                    withAnimation(.easeInOut) {
                        pageIndex = index
                        showText = false
                        starIsExpanded = false
                        secretUnlocked = false
                        resetEmoji()
                    }
                }
            }
        }
        .padding(.horizontal, 25)
    }
    
    var navigationButtons: some View {
        HStack {
            Button("Back") {
                withAnimation {
                    pageIndex = max(pageIndex - 1, 0)
                    showText = false
                    starIsExpanded = false
                    secretUnlocked = false
                    resetEmoji()
                }
            }
            .disabled(pageIndex == 0)
            
            Spacer()
            
            Button("Next") {
                withAnimation {
                    pageIndex = min(pageIndex + 1, pages.count - 1)
                    showText = false
                    starIsExpanded = false
                    secretUnlocked = false
                    resetEmoji()
                }
            }
            .disabled(pageIndex == pages.count - 1)
        }
        .font(.headline)
        .foregroundStyle(textColor)
        .padding(.horizontal, 40)
        .padding(.bottom, 30)
    }
    
    func resetEmoji() {
        dragOffset = .zero
        scaleAmount = 1.0
        rotationAngle = .zero
    }
}

#Preview {
    ContentView()
}
