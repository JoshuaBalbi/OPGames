//
//  CrewChallengeView.swift
//  OP Games
//
//  Created by Joshua Balbi on 3/20/26.
//


import SwiftUI

struct CrewChallengeView: View {
    @StateObject private var viewModel = CrewChallengeViewModel()
    @State private var showHowToPlay = false
    @State private var showLeaderboard = false

    private let twoColumnGrid = [
        GridItem(.flexible(), spacing: 18),
        GridItem(.flexible(), spacing: 18)
    ]

    private let fiveColumnGrid = Array(repeating: GridItem(.flexible(), spacing: 8), count: 5)

    var body: some View {
        GeometryReader { geo in
            ZStack {
                LinearGradient(
                    colors: [
                        Color(red: 0.10, green: 0.09, blue: 0.18),
                        Color(red: 0.18, green: 0.10, blue: 0.28),
                        Color(red: 0.10, green: 0.10, blue: 0.16)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()

                if viewModel.isLoading {
                    ProgressView("Loading Crew Challenge...")
                        .tint(.white)
                        .foregroundStyle(.white)
                } else if let errorMessage = viewModel.errorMessage {
                    VStack(spacing: 12) {
                        Text(errorMessage)
                            .foregroundColor(.red)
                            .multilineTextAlignment(.center)

                        Button("Retry") {
                            viewModel.loadData()
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(.purple)
                    }
                    .padding()
                } else if viewModel.showFinalResult {
                    finalResultView(size: geo.size)
                } else {
                    activeGameView(size: geo.size)
                }
            }
        }
        .navigationTitle("Build Your Crew")
        .navigationBarTitleDisplayMode(.inline)
        .navigationDestination(isPresented: $showLeaderboard) {
            LeaderboardView()
        }
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    showHowToPlay = true
                } label: {
                    Image(systemName: "info.circle")
                        .foregroundStyle(Color.yellow)
                }
            }
        }
        .alert("How to Play", isPresented: $showHowToPlay) {
            Button("Got it!", role: .cancel) { }
        } message: {
            Text("""
Choose one crew member from each category.

- The category positions stay fixed.
- Pick one each round.
- After each choice, only the unselected categories refresh.
- At the end, your full crew is shown.
- Completing the game adds 1 coin to your bank.

Lower total time is better.
""")
        }
        .onAppear {
            if viewModel.allCrewData.isEmpty {
                viewModel.loadData()
            }
        }
    }

    private func activeGameView(size: CGSize) -> some View {
        let horizontalPadding: CGFloat = 20
        let spacing: CGFloat = 18
        let tileWidth = (size.width - (horizontalPadding * 2) - spacing) / 2
        let tileHeight = min(105, (size.height - 260) / 5)

        return VStack(spacing: 10) {
            VStack(spacing: 6) {
                Text("Round \(viewModel.usedCategories.count + 1): Choose a crew member!")
                    .font(.system(size: 26, weight: .bold))
                    .foregroundStyle(.white)
                    .multilineTextAlignment(.center)

                Text("Selected: \(viewModel.usedCategories.count) / \(viewModel.categoryOrder.count)")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.white.opacity(0.82))
            }
            .padding(.top, 8)

            LazyVGrid(columns: twoColumnGrid, spacing: 12) {
                ForEach(viewModel.categoryOrder, id: \.self) { category in
                    if let choice = viewModel.currentChoices.first(where: { $0.category == category }) {
                        let isUsed = viewModel.isCategorySelected(category)

                        CompactCrewMemberTile(
                            choice: choice,
                            isGrayedOut: isUsed,
                            opacity: isUsed ? 1.0 : viewModel.fadeOpacity,
                            width: tileWidth,
                            height: tileHeight,
                            isLocked: viewModel.isTransitioning,
                            isFreshlySelected: viewModel.recentlyCompletedCategory == category
                        ) {
                            Task {
                                await viewModel.onMemberSelected(choice)
                            }
                        }
                    }
                }
            }
            .padding(.horizontal, horizontalPadding)

            Spacer(minLength: 6)
        }
        .animation(.easeInOut(duration: 0.18), value: viewModel.currentChoices)
        .animation(.spring(response: 0.32, dampingFraction: 0.88), value: viewModel.usedCategories)
    }

    private func finalResultView(size: CGSize) -> some View {
        VStack(spacing: 10) {
            Spacer(minLength: 8)

            Text("Your Final Crew:")
                .font(.system(size: 28, weight: .bold))
                .foregroundStyle(.white)

            if viewModel.coinsAwardedThisRun > 0 {
                Label("+\(viewModel.coinsAwardedThisRun) coin added to your bank", systemImage: "bitcoinsign.circle.fill")
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(.yellow)
                    .transition(.scale.combined(with: .opacity))
            }

            finalCrewGrid(size: size)

            Text("One Piece found in:")
                .font(.system(size: 26, weight: .bold))
                .foregroundStyle(.white)
                .padding(.top, 6)

            Text(viewModel.formattedAverageTime())
                .font(.system(size: 32, weight: .heavy))
                .foregroundStyle(.yellow)
                .multilineTextAlignment(.center)

            VStack(spacing: 14) {
                Button("New Game") {
                    viewModel.restartGame()
                }
                .buttonStyle(.borderedProminent)
                .tint(.purple)

                Button("Leaderboard") {
                    showLeaderboard = true
                }
                .buttonStyle(.bordered)
                .tint(.yellow)
            }
            .controlSize(.large)
            .padding(.top, 4)

            Spacer()
        }
        .padding(.horizontal, 14)
        .animation(.spring(response: 0.32, dampingFraction: 0.88), value: viewModel.showFinalResult)
    }

    private func finalCrewGrid(size: CGSize) -> some View {
        let crew = viewModel.sortedFinalCrew()

        return LazyVGrid(columns: fiveColumnGrid, spacing: 10) {
            ForEach(crew) { choice in
                FinalCrewCompactTile(choice: choice)
            }
        }
        .padding(.horizontal, 6)
    }
}

struct CompactCrewMemberTile: View {
    let choice: CrewChallengeViewModel.CrewChoice
    let isGrayedOut: Bool
    let opacity: Double
    let width: CGFloat
    let height: CGFloat
    let isLocked: Bool
    let isFreshlySelected: Bool
    let onTap: () -> Void

    var body: some View {
        Button {
            guard !isGrayedOut, !isLocked else { return }
            onTap()
        } label: {
            VStack(spacing: 2) {
                Text(choice.category)
                    .font(.system(size: 13, weight: .bold))
                    .foregroundColor(.white)
                    .lineLimit(1)

                VStack(spacing: 2) {
                    Group {
                        if let uiImage = UIImage(named: choice.member.imageFileName) {
                            Image(uiImage: uiImage)
                                .resizable()
                                .scaledToFill()
                        } else if let placeholder = UIImage(named: "placeholder") {
                            Image(uiImage: placeholder)
                                .resizable()
                                .scaledToFill()
                        } else {
                            Image(systemName: "person.fill")
                                .font(.system(size: 28))
                                .foregroundColor(.gray)
                        }
                    }
                    .frame(width: width * 0.45, height: height * 0.75)
                    .clipped()
                    .clipShape(RoundedRectangle(cornerRadius: 8))
                    .grayscale(isGrayedOut ? 1.0 : 0.0)
                    .opacity(isGrayedOut ? 0.45 : opacity)

                    Text(choice.member.name)
                        .font(.system(size: 11.5, weight: .medium))
                        .foregroundColor(.white)
                        .multilineTextAlignment(.center)
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                        .padding(.horizontal, 4)
                }
                .frame(width: width * 0.80, height: height)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color.white.opacity(0.07))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(isFreshlySelected ? Color.yellow : Color.purple.opacity(0.9), lineWidth: isFreshlySelected ? 2.8 : 2)
                )
                .scaleEffect(isFreshlySelected ? 1.03 : 1.0)
                .opacity(isLocked && !isGrayedOut ? 0.88 : 1.0)
            }
        }
        .buttonStyle(.plain)
        .disabled(isGrayedOut || isLocked)
        .animation(.spring(response: 0.28, dampingFraction: 0.82), value: isFreshlySelected)
        .animation(.easeInOut(duration: 0.18), value: isLocked)
    }
}

struct FinalCrewCompactTile: View {
    let choice: CrewChallengeViewModel.CrewChoice

    var body: some View {
        VStack(spacing: 3) {
            Text(choice.category)
                .font(.system(size: 10, weight: .bold))
                .foregroundStyle(.white)
                .multilineTextAlignment(.center)
                .lineLimit(1)
                .minimumScaleFactor(0.7)

            ZStack {
                RoundedRectangle(cornerRadius: 10)
                    .fill(Color.white.opacity(0.10))

                Group {
                    if let uiImage = UIImage(named: choice.member.imageFileName) {
                        Image(uiImage: uiImage)
                            .resizable()
                            .scaledToFit()
                    } else if let placeholder = UIImage(named: "placeholder") {
                        Image(uiImage: placeholder)
                            .resizable()
                            .scaledToFit()
                    } else {
                        Image(systemName: "person.fill")
                            .foregroundColor(.gray)
                    }
                }
                .padding(4)
            }
            .frame(height: 72)

            Text(choice.member.name)
                .font(.system(size: 10))
                .foregroundStyle(.white)
                .multilineTextAlignment(.center)
                .lineLimit(2)
                .minimumScaleFactor(0.7)
        }
    }
}
