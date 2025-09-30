//
//  ContentView.swift
//  Cat Clicker
//
//  Created by Lauren Hsueh on 9/7/25.
//
import SwiftUI
import AVFoundation

struct ContentView: View {
    var body: some View {
        NavigationStack {
            OnboardingView()
        }

    }
}


class AudioManager {
    static let shared = AudioManager()
    var backgroundPlayer: AVAudioPlayer?
    var sfxPlayer: AVAudioPlayer?
    
    func playBackgroundMusic(named fileName: String) {
        guard let url = Bundle.main.url(forResource: fileName, withExtension: "mp3") else {
            print("Could not find \(fileName).mp3")
            return
        }
        do {
            backgroundPlayer = try AVAudioPlayer(contentsOf: url)
            backgroundPlayer?.numberOfLoops = -1
            backgroundPlayer?.volume = 0.4
            backgroundPlayer?.play()
        } catch {
            print("Failed to play background music: \(error.localizedDescription)")
        }
    }
    
    func playSFX(named fileName: String, startTime: TimeInterval = 0) {
        guard let url = Bundle.main.url(forResource: fileName, withExtension: "mp3") else {
            print("Could not find \(fileName).mp3")
            return
        }
        do {
            sfxPlayer = try AVAudioPlayer(contentsOf: url)
            sfxPlayer?.currentTime = startTime
            sfxPlayer?.volume = 1.0
            sfxPlayer?.play()
        } catch {
            print("Failed to play SFX: \(error.localizedDescription)")
        }
    }
    
    func stopBackgroundMusic() {
        backgroundPlayer?.stop()
    }
}

struct Award: Identifiable, Equatable { //identifiable gives id and equatable allows state comparison
    let id = UUID()
    let title: String
    let milestone: Int
    let level: Int
}

struct Food: Identifiable {
    let id = UUID()
    var x: CGFloat
    var y: CGFloat
    var size: CGFloat = 150
    var image: String
}

struct Bomb: Identifiable {
    let id = UUID()
    var x: CGFloat
    var y: CGFloat
    var size: CGFloat = 150
}

struct OnboardingView: View {
    @State private var currentIndex = 0
    @State private var fadeOut = false
    @State private var showStartView = false

    private let storySlides = [
        "Long ago in a galaxy far far away, there lived a hungry cat.",
        "She lived a peaceful life, eating junk food with all her heart.",
        "However, it all changed when the fire nation attacked (with bombs).",
        "Help her continue living her peaceful life eating junk food without getting blown up."
    ]
    
    var body: some View {
        ZStack {
            LinearGradient(gradient: Gradient(colors: [.black, .black.opacity(0.8)]),
                           startPoint: .top,
                           endPoint: .bottom)
                .ignoresSafeArea()
            
            if !showStartView {
                VStack {
                    Spacer()
                    Text(storySlides[currentIndex])
                        .font(.title)
                        .fontWeight(.semibold)
                        .foregroundColor(.yellow)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 40)
                        .rotation3DEffect(
                            .degrees(25),
                            axis: (x: 1, y: 0, z: 0),
                            perspective: 0.5
                        )
                        .transition(
                            AnyTransition.asymmetric(
                                insertion: .move(edge: .bottom).combined(with: .opacity),
                                removal: .move(edge: .top).combined(with: .opacity)
                            )
                        )
                        .id(currentIndex)
                        .animation(.easeInOut(duration: 0.8), value: currentIndex)
                        .padding(.bottom, 100)
                    
                    Spacer()
                    VStack(spacing: 8) {
                        Image(systemName: "arrow.up")
                            .font(.largeTitle)
                            .foregroundColor(.yellow)
                            .opacity(0.8)
                            .offset(y: -5)
                            .animation(
                                Animation.easeInOut(duration: 0.8).repeatForever(autoreverses: true),
                                value: currentIndex
                            )
                        Text("Swipe Up")
                            .font(.headline)
                            .foregroundColor(.yellow.opacity(0.8))
                    }
                    .padding(.bottom, 60)
                }
                .gesture(
                    DragGesture(minimumDistance: 50, coordinateSpace: .local)
                        .onEnded { value in
                            if value.translation.height < 0 {
                                if currentIndex < storySlides.count - 1 {
                                    withAnimation(.easeInOut(duration: 0.8)) {
                                        currentIndex += 1
                                    }
                                } else {
                                    withAnimation(.easeInOut(duration: 1.0)) {
                                        fadeOut = true
                                    }
                                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                                        showStartView = true
                                    }
                                }
                            }
                        }
                )
                .opacity(fadeOut ? 0 : 1)
            } else {
                StartView()
                    .transition(.opacity)
                    .animation(.easeInOut(duration: 1.0), value: showStartView)
            }
        }
    }
}
struct StartView: View {
    @State private var isYomping = false
    var body: some View {
        ZStack{
            Image("background")
                .resizable()
                .scaledToFill()
                .ignoresSafeArea()
            Image(isYomping ? "catopenl1" : "catclosel1")
                .resizable()
                .frame(width: 600, height: 600)
                .ignoresSafeArea()
                .padding(.bottom, -300)
            VStack(spacing: 30) {
                VStack {
                    Text("Pop Cat \nClicker")
                        .font(.system(size: 60, weight: .black))
                        .foregroundColor(.white)
                        .multilineTextAlignment(.center)
                        .frame(height: 150)
                        .padding(.bottom, 10)
                    Text("Eat food not bombs.")
                        .font(.system(size: 20, weight: .regular))
                        .foregroundColor(.white)
                        .padding(.bottom, 30)
                    NavigationLink(destination: GameView()
                        .navigationBarBackButtonHidden(true)) {
                        Text("Start Game")
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                            .padding()
                            .frame(width: 200)
                            .background(Color.orange)
                            .cornerRadius(30)
                            .zIndex(10)
                            .simultaneousGesture(
                                DragGesture(minimumDistance: 0)
                                    .onChanged { _ in
                                            if !isYomping {
                                            isYomping = true
                                        }
                                    }
                                    .onEnded { _ in
                                        isYomping = false
                                    }
                            )
                    }
                }
                .navigationBarBackButtonHidden(true)
                .padding(.bottom, 300)
            }
        }
    }
}
struct GameView: View {
    @State private var clickCount = 0
    @State private var lifeCount = 3
    @State private var currentAward: Award? = nil //swiftui's fun little optional variables
    @State private var time = 30
    @State private var gameOver = false
    @AppStorage("highScore") private var highScore = 0
    @State private var timer: Timer? = nil
    @State private var isYomping = false
    @State private var level = 1
    let screenWidth = UIScreen.main.bounds.width
    let screenHeight = UIScreen.main.bounds.height
    @State private var foods: [Food] = []
    @State private var bombs: [Bomb] = []
    @State private var showRedFlash = false
    @State private var catShake = false
    @State private var showAward = false
    @State private var eatTrigger = 0
    @State private var bombTrigger = 0

    
    let awards = [
        Award(title: "Five Click Level up!", milestone: 5, level: 2),
        Award(title: "Ten Click Level up!", milestone: 10, level: 3),
    ]

    func click() {
        clickCount += 1
        eatTrigger += 1
        AudioManager.shared.playSFX(named: "eat", startTime: 1.5)
        for award in awards {
            if clickCount == award.milestone {
                currentAward = award
                level = award.level
                showAward = true
                DispatchQueue.main.asyncAfter(deadline: .now() + 2) { withAnimation(.easeInOut(duration: 0.5)) { showAward = false } }
            }
        }
    }
    func bombclick() {
        lifeCount -= 1
        bombTrigger += 1
        showRedFlash = true
        AudioManager.shared.playSFX(named: "explode")
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            showRedFlash = false
        }
        withAnimation(.linear(duration: 0.05).repeatCount(6, autoreverses: true)) {
            catShake = true
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
            catShake = false
        }
        if lifeCount == 0 {
            endGame()
        }
    }

    var body: some View {
        VStack(spacing: 30) {
            if gameOver {
                ZStack {
                    Image("background")
                        .resizable()
                        .scaledToFill()
                        .ignoresSafeArea()
                    VStack(spacing: 20) {
                        Text("Your Score: \(clickCount)")
                            .font(.system(size: 30, weight: .black))
                            .foregroundColor(.white)
                            .multilineTextAlignment(.center)
                        
                        Text("High Score: \(highScore)")
                            .font(.system(size: 30, weight: .black))
                            .foregroundColor(.orange)
                            .multilineTextAlignment(.center)
                        
                        NavigationLink(destination: GameView().navigationBarBackButtonHidden(true)) {
                            Text("Play Again")
                                .font(.title2)
                                .fontWeight(.bold)
                                .foregroundColor(.black)
                                .padding()
                                .frame(width: 200)
                                .background(Color.white)
                                .cornerRadius(30)
                        }
                    }
                }
            } else {
                ZStack {
                    Image("background")
                        .resizable()
                        .scaledToFill()
                        .ignoresSafeArea()
                    if showRedFlash {
                        Color.red
                            .opacity(0.5)
                            .ignoresSafeArea()
                            .transition(.opacity)
                    }
                    if showAward, let award = currentAward {
                        VStack {
                            Spacer()
                            VStack(spacing: 8) {
                                Text("Award Unlocked!")
                                    .font(.title2)
                                    .fontWeight(.bold)
                                    .foregroundColor(.white)
                                Text(award.title)
                                    .font(.headline)
                                    .foregroundColor(.white.opacity(0.9))
                            }
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(.ultraThinMaterial)
                            .animation(.spring(response: 0.6, dampingFraction: 0.7), value: showAward)
                        }
                        .zIndex(1)
                    }
                    VStack() {
                        HStack() {
                            HStack(){
                                Image("heart")
                                    .resizable()
                                    .frame(width: 40, height: 40)
                                    .opacity(lifeCount >= 1 ? 1 : 0)
                                Image("heart")
                                    .resizable()
                                    .frame(width: 40, height: 40)
                                    .opacity(lifeCount >= 2 ? 1 : 0)
                                Image("heart")
                                    .resizable()
                                    .frame(width: 40, height: 40)
                                    .opacity(lifeCount >= 3 ? 1 : 0)
                            }
                            Spacer()
                            VStack(spacing: 20){
                                Text("Clicks: \(clickCount)")
                                    .font(.title)
                                    .fontWeight(.bold)
                                    .foregroundColor(Color.white)
                                Text("Timer: \(time)")
                                    .font(.title)
                                    .fontWeight(.bold)
                                    .foregroundColor(Color.white)
                            }
                        }
                        .padding(.horizontal, 60.0)
                        .padding(.top, 40.0)
                        Spacer()
                        Image(isYomping ? "catopenl\(level)" : "catclosel\(level)")
                            .resizable()
                            .frame(width: 400, height: 400)
                            .padding(.bottom, -40)
                            .offset(x: catShake ? -15 : 0)
                    }
                    ForEach(foods) { food in
                        Image(food.image)
                            .resizable()
                            .frame(width: food.size, height: food.size)
                            .position(x: food.x, y: food.y)
                            .gesture(
                                DragGesture(minimumDistance: 0)
                                    .onChanged { _ in
                                        if !isYomping {
                                            isYomping = true
                                        }
                                    }
                                    .onEnded { _ in
                                        isYomping = false
                                        click()
                                        foods.removeAll { $0.id == food.id }
                                    }
                            )
                    }
                    ForEach(bombs) { bomb in
                        Image("bomb")
                            .resizable()
                            .frame(width: bomb.size, height: bomb.size)
                            .position(x: bomb.x, y: bomb.y)
                            .gesture(
                                DragGesture(minimumDistance: 0)
                                    .onChanged { _ in
                                        if !isYomping {
                                            isYomping = true
                                        }
                                    }
                                    .onEnded { _ in
                                        isYomping = false
                                        bombclick()
                                        bombs.removeAll { $0.id == bomb.id }
                                    }
                            )
                    }
                }
            }
        }
        .onAppear {
            startGame()
            startFood()
            startBomb()
            AudioManager.shared.playBackgroundMusic(named: "backgroundmusic")
        }
        .onDisappear {
            AudioManager.shared.stopBackgroundMusic()
        }
        .sensoryFeedback(.impact(weight: .medium, intensity: 0.7), trigger: eatTrigger)
        .sensoryFeedback(.error, trigger: bombTrigger)
    }
    func startFood() {
        timer = Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true) { _ in
            if foods.count < 15 {
                let newFood = Food(
                    x: CGFloat.random(in: 70...(screenWidth - 70)),
                    y: CGFloat.random(in: 100...(screenHeight / 1.5)),
                    image: "food\(Int.random(in: 1...5))"
                )
                withAnimation(.linear(duration: 0.1)) { //appear
                    foods.append(newFood)
                }
            }
            for index in foods.indices {
                withAnimation(.linear(duration: 0.5)) { //shrink
                    foods[index].size -= 20
                }
            }
            foods.removeAll { $0.size <= 0 }
        }
    }
    func startBomb() {
        timer = Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true) { _ in
            if bombs.count < 4 {
                let newBomb = Bomb(
                    x: CGFloat.random(in: 70...(screenWidth - 70)),
                    y: CGFloat.random(in: 100...(screenHeight / 1.5)),
                )
                withAnimation(.linear(duration: 0.1)) { //appear
                    bombs.append(newBomb)
                }
            }
            for index in bombs.indices {
                withAnimation(.linear(duration: 0.5)) { //shrink
                    bombs[index].size -= 20
                }
            }
            bombs.removeAll { $0.size <= 0 }
        }
    }
    func startGame() {
        clickCount = 0
        time = 30
        lifeCount = 3
        gameOver = false
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { _ in
            if time > 0 {
                time -= 1
            } else {
                endGame()
            }
        }
    }

    func endGame() {
        timer?.invalidate()
        timer = nil
        gameOver = true
        
        AudioManager.shared.stopBackgroundMusic()
        AudioManager.shared.playSFX(named: "congrats")
        
        // Update high score
        if clickCount > highScore {
            highScore = clickCount
        }
    }
}

#Preview {
    ContentView()
}
