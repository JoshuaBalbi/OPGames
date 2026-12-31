//
//  BountyChallengeView.swift
//  OP Games
//
//  Created by Joshua Balbi on 3/19/26.
//


import SwiftUI

struct BountyChallengeView: View {
    @StateObject private var viewModel = BountyChallengeViewModel()
    @State private var showHowToPlay = false
    @State private var showLeaderboard = false

    private let layout: [[Int]] = [
        [0, 1, 2],
        [3, 4, 5],
        [6, 7],
        [8, 9]
    ]

    var body: some View {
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

            ScrollView {
                VStack(spacing: 12) {
                    if viewModel.isLoading {
                        ProgressView("Loading Bounty Challenge...")
                            .tint(.white)
                            .foregroundStyle(.white)
                            .padding(.top, 40)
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
                        .padding(.top, 40)
                    } else if viewModel.categoryOrder.count == 10,
                              viewModel.currentChoices.count == viewModel.categoryOrder.count {
                        contentView
                    } else {
                        ProgressView("Preparing Game...")
                            .tint(.white)
                            .foregroundStyle(.white)
                            .padding(.top, 40)
                    }
                }
                .padding(.horizontal, 8)
                .padding(.vertical, 8)
            }
        }
        .navigationTitle("Bounty Challenge")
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
        .alert("How to Play Bounty Challenge", isPresented: $showHowToPlay) {
            Button("Got it!", role: .cancel) { }
        } message: {
            Text("""
Create the most powerful pirate by selecting one trait from each category!

- You'll be shown a random character for each of the 10 categories.
- Each category represents a unique trait — choose the best option that will contribute to your ultimate pirate's power.
- Once all traits are selected, your pirate's total bounty will be revealed.
- Completing the game adds 1 coin to your bank.

Can you build the most feared pirate on the seas?
""")
        }
        .onAppear {
            if viewModel.allData.isEmpty {
                viewModel.loadData()
            }
        }
    }

    private var contentView: some View {
        VStack(spacing: 10) {
            headerCard

            VStack(spacing: 8) {
                ForEach(layout, id: \.self) { row in
                    if row.count == 3 {
                        HStack {
                            ForEach(row, id: \.self) { index in
                                if index < viewModel.categoryOrder.count,
                                   index < viewModel.currentChoices.count {
                                    let category = viewModel.categoryOrder[index]
                                    let character = viewModel.currentChoices[index]

                                    Spacer(minLength: 0)
                                    BountyCharacterTile(
                                        category: category,
                                        character: character,
                                        isSelected: viewModel.isCategorySelected(category) && !viewModel.showFinalBounty,
                                        isGameFinished: viewModel.showFinalBounty,
                                        isInteractionLocked: viewModel.isSelectionLocked,
                                        isFreshlySelected: viewModel.recentlyCompletedCategory == category
                                    ) {
                                        viewModel.onCharacterSelected(character, in: category)
                                    }
                                    Spacer(minLength: 0)
                                }
                            }
                        }
                    } else {
                        HStack {
                            Spacer()
                            ForEach(row, id: \.self) { index in
                                if index < viewModel.categoryOrder.count,
                                   index < viewModel.currentChoices.count {
                                    let category = viewModel.categoryOrder[index]
                                    let character = viewModel.currentChoices[index]

                                    BountyCharacterTile(
                                        category: category,
                                        character: character,
                                        isSelected: viewModel.isCategorySelected(category) && !viewModel.showFinalBounty,
                                        isGameFinished: viewModel.showFinalBounty,
                                        isInteractionLocked: viewModel.isSelectionLocked,
                                        isFreshlySelected: viewModel.recentlyCompletedCategory == category
                                    ) {
                                        viewModel.onCharacterSelected(character, in: category)
                                    }
                                    .padding(.horizontal, 18)
                                }
                            }
                            Spacer()
                        }
                    }
                }
            }

            if !viewModel.showFinalBounty {
                Text("Chosen: \(viewModel.usedCategories.count) / \(viewModel.categoryOrder.count)")
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(.white.opacity(0.9))
                    .padding(.top, 6)
            }

            if viewModel.showFinalBounty {
                HStack(spacing: 16) {
                    Button("Play Again") {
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
                .padding(.top, 12)
            }
        }
        .animation(.easeInOut(duration: 0.20), value: viewModel.currentChoices)
        .animation(.spring(response: 0.32, dampingFraction: 0.88), value: viewModel.showFinalBounty)
    }

    private var headerCard: some View {
        VStack(spacing: 8) {
            if viewModel.showFinalBounty {
                Text("Your Total Bounty:")
                    .font(.headline)
                    .foregroundStyle(.white)

                Text("$\(formattedBounty(viewModel.totalBounty()))")
                    .font(.system(size: 30, weight: .bold))
                    .foregroundColor(.yellow)

                if viewModel.coinsAwardedThisRun > 0 {
                    Label("+\(viewModel.coinsAwardedThisRun) coin added to your bank", systemImage: "bitcoinsign.circle.fill")
                        .font(.subheadline.weight(.semibold))
                        .foregroundColor(.yellow)
                        .transition(.scale.combined(with: .opacity))
                }

                Divider()
                    .overlay(Color.white.opacity(0.25))
            } else {
                Text(viewModel.instructions)
                    .font(.footnote)
                    .foregroundStyle(.white.opacity(0.85))
                    .multilineTextAlignment(.center)
                    .padding(.bottom, 4)
            }
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color.white.opacity(0.08))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(Color.yellow.opacity(0.55), lineWidth: 1.4)
        )
    }

    private func formattedBounty(_ value: Int) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        return formatter.string(from: NSNumber(value: value)) ?? "\(value)"
    }
}

struct BountyCharacterTile: View {
    let category: String
    let character: BountyCharacter
    let isSelected: Bool
    let isGameFinished: Bool
    let isInteractionLocked: Bool
    let isFreshlySelected: Bool
    let onTap: () -> Void

    var body: some View {
        VStack(spacing: 4) {
            Text(category)
                .font(.caption.bold())
                .foregroundStyle(.white)
                .multilineTextAlignment(.center)
                .frame(width: 100, height: 24)

            Button {
                guard !isSelected, !isGameFinished, !isInteractionLocked else { return }
                onTap()
            } label: {
                VStack(spacing: 4) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 8)
                            .fill(Color.gray.opacity(0.12))
                            .frame(width: 80, height: 80)

                        if let image = UIImage(named: character.imageFileName) {
                            Image(uiImage: image)
                                .resizable()
                                .scaledToFill()
                                .frame(width: 80, height: 80)
                                .clipShape(RoundedRectangle(cornerRadius: 8))
                                .saturation(isSelected ? 0 : 1)
                                .opacity(isSelected ? 0.4 : 1.0)
                        } else if let placeholder = UIImage(named: "placeholder.png") {
                            Image(uiImage: placeholder)
                                .resizable()
                                .scaledToFill()
                                .frame(width: 80, height: 80)
                                .clipShape(RoundedRectangle(cornerRadius: 8))
                                .opacity(isSelected ? 0.4 : 1.0)
                        } else {
                            Image(systemName: "person.fill")
                                .font(.system(size: 28))
                                .foregroundColor(.gray)
                        }
                    }

                    Text(character.name)
                        .font(.caption)
                        .foregroundColor(isSelected ? .secondary : .white)
                        .multilineTextAlignment(.center)
                        .lineLimit(2)
                        .minimumScaleFactor(0.8)
                        .frame(width: 82, height: 34)
                }
                .padding(4)
                .background(
                    RoundedRectangle(cornerRadius: 10)
                        .fill(Color.white.opacity(0.07))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 10)
                        .stroke(borderColor, lineWidth: isFreshlySelected ? 2.8 : 1.5)
                )
                .scaleEffect(isFreshlySelected ? 1.03 : 1.0)
                .opacity(isInteractionLocked && !isSelected ? 0.88 : 1.0)
            }
            .buttonStyle(.plain)
            .disabled(isSelected || isGameFinished || isInteractionLocked)
        }
        .animation(.spring(response: 0.28, dampingFraction: 0.82), value: isFreshlySelected)
        .animation(.easeInOut(duration: 0.18), value: isInteractionLocked)
    }

    private var borderColor: Color {
        if isGameFinished { return .gray }
        if isSelected { return .gray }
        if isFreshlySelected { return .yellow }
        return .purple
    }
}


//
//import SwiftUI
//
//struct BountyChallengeView: View {
//    @StateObject private var viewModel = BountyChallengeViewModel()
//    @State private var showHowToPlay = false
//
//    private let layout: [[Int]] = [
//        [0, 1, 2],
//        [3, 4, 5],
//        [6, 7],
//        [8, 9]
//    ]
//
//    var body: some View {
//        ScrollView {
//            VStack(spacing: 12) {
//                if viewModel.isLoading {
//                    ProgressView("Loading Bounty Challenge...")
//                        .padding(.top, 40)
//                } else if let errorMessage = viewModel.errorMessage {
//                    VStack(spacing: 12) {
//                        Text(errorMessage)
//                            .foregroundColor(.red)
//                            .multilineTextAlignment(.center)
//
//                        Button("Retry") {
//                            viewModel.loadData()
//                        }
//                        .buttonStyle(.borderedProminent)
//                    }
//                    .padding(.top, 40)
//                } else if viewModel.categoryOrder.count == 10,
//                          viewModel.currentChoices.count == viewModel.categoryOrder.count {
//                    contentView
//                } else {
//                    ProgressView("Preparing Game...")
//                        .padding(.top, 40)
//                }
//            }
//            .padding(.horizontal, 8)
//            .padding(.vertical, 8)
//        }
//        .navigationTitle("Bounty Challenge")
//        .navigationBarTitleDisplayMode(.inline)
//        .toolbar {
//            ToolbarItem(placement: .topBarTrailing) {
//                Button {
//                    showHowToPlay = true
//                } label: {
//                    Image(systemName: "info.circle")
//                }
//            }
//        }
//        .alert("How to Play Bounty Challenge", isPresented: $showHowToPlay) {
//            Button("Got it!", role: .cancel) { }
//        } message: {
//            Text("""
//Create the most powerful pirate by selecting one trait from each category!
//
//- You'll be shown a random character for each of the 10 categories.
//- Each category represents a unique trait — choose the best option that will contribute to your ultimate pirate's power.
//- Once all traits are selected, your pirate's total bounty will be revealed.
//
//Can you build the most feared pirate on the seas?
//""")
//        }
//        .onAppear {
//            if viewModel.allData.isEmpty {
//                viewModel.loadData()
//            }
//        }
//    }
//
//    private var contentView: some View {
//        VStack(spacing: 10) {
//            if viewModel.showFinalBounty {
//                Text("Your Total Bounty:")
//                    .font(.headline)
//
//                Text("$\(formattedBounty(viewModel.totalBounty()))")
//                    .font(.system(size: 30, weight: .bold))
//                    .foregroundColor(.purple)
//
//                Divider()
//            } else {
//                Text(viewModel.instructions)
//                    .font(.footnote)
//                    .multilineTextAlignment(.center)
//                    .padding(.bottom, 4)
//            }
//
//            VStack(spacing: 8) {
//                ForEach(layout, id: \.self) { row in
//                    if row.count == 3 {
//                        HStack {
//                            ForEach(row, id: \.self) { index in
//                                if index < viewModel.categoryOrder.count, index < viewModel.currentChoices.count {
//                                    let category = viewModel.categoryOrder[index]
//                                    let character = viewModel.currentChoices[index]
//
//                                    Spacer(minLength: 0)
//                                    BountyCharacterTile(
//                                        category: category,
//                                        character: character,
//                                        isSelected: viewModel.isCategorySelected(category) && !viewModel.showFinalBounty,
//                                        isGameFinished: viewModel.showFinalBounty
//                                    ) {
//                                        viewModel.onCharacterSelected(character, in: category)
//                                    }
//                                    Spacer(minLength: 0)
//                                }
//                            }
//                        }
//                    } else {
//                        HStack {
//                            Spacer()
//                            ForEach(row, id: \.self) { index in
//                                if index < viewModel.categoryOrder.count, index < viewModel.currentChoices.count {
//                                    let category = viewModel.categoryOrder[index]
//                                    let character = viewModel.currentChoices[index]
//
//                                    BountyCharacterTile(
//                                        category: category,
//                                        character: character,
//                                        isSelected: viewModel.isCategorySelected(category) && !viewModel.showFinalBounty,
//                                        isGameFinished: viewModel.showFinalBounty
//                                    ) {
//                                        viewModel.onCharacterSelected(character, in: category)
//                                    }
//                                    .padding(.horizontal, 18)
//                                }
//                            }
//                            Spacer()
//                        }
//                    }
//                }
//            }
//
//            if !viewModel.showFinalBounty {
//                Text("Chosen: \(viewModel.usedCategories.count) / \(viewModel.categoryOrder.count)")
//                    .font(.subheadline.weight(.bold))
//                    .padding(.top, 6)
//            }
//
//            if viewModel.showFinalBounty {
//                HStack(spacing: 16) {
//                    Button("Play Again") {
//                        viewModel.restartGame()
//                    }
//                    .buttonStyle(.borderedProminent)
//
//                    Button("Leaderboard") {
//                        // Goes nowhere for now
//                    }
//                    .buttonStyle(.bordered)
//                }
//                .padding(.top, 12)
//            }
//        }
//    }
//
//    private func formattedBounty(_ value: Int) -> String {
//        let formatter = NumberFormatter()
//        formatter.numberStyle = .decimal
//        return formatter.string(from: NSNumber(value: value)) ?? "\(value)"
//    }
//}
//
//struct BountyCharacterTile: View {
//    let category: String
//    let character: BountyCharacter
//    let isSelected: Bool
//    let isGameFinished: Bool
//    let onTap: () -> Void
//
//    var body: some View {
//        VStack(spacing: 4) {
//            Text(category)
//                .font(.caption.bold())
//                .multilineTextAlignment(.center)
//                .frame(width: 100, height: 24)
//
//            Button {
//                if !isSelected && !isGameFinished {
//                    onTap()
//                }
//            } label: {
//                VStack(spacing: 4) {
//                    ZStack {
//                        RoundedRectangle(cornerRadius: 8)
//                            .fill(Color.gray.opacity(0.12))
//                            .frame(width: 80, height: 80)
//
//                        if let image = UIImage(named: character.imageFileName) {
//                            Image(uiImage: image)
//                                .resizable()
//                                .scaledToFill()
//                                .frame(width: 80, height: 80)
//                                .clipShape(RoundedRectangle(cornerRadius: 8))
//                                .saturation(isSelected ? 0 : 1)
//                                .opacity(isSelected ? 0.4 : 1.0)
//                        } else if let placeholder = UIImage(named: "placeholder.png") {
//                            Image(uiImage: placeholder)
//                                .resizable()
//                                .scaledToFill()
//                                .frame(width: 80, height: 80)
//                                .clipShape(RoundedRectangle(cornerRadius: 8))
//                                .opacity(isSelected ? 0.4 : 1.0)
//                        } else {
//                            Image(systemName: "person.fill")
//                                .font(.system(size: 28))
//                                .foregroundColor(.gray)
//                        }
//                    }
//
//                    Text(character.name)
//                        .font(.caption)
//                        .foregroundColor(isSelected ? .secondary : .primary)
//                        .multilineTextAlignment(.center)
//                        .lineLimit(2)
//                        .minimumScaleFactor(0.8)
//                        .frame(width: 82, height: 34)
//                }
//                .padding(4)
//                .overlay(
//                    RoundedRectangle(cornerRadius: 10)
//                        .stroke(
//                            (isSelected || isGameFinished) ? Color.gray : Color.purple,
//                            lineWidth: 1.5
//                        )
//                )
//            }
//            .buttonStyle(.plain)
//            .disabled(isSelected || isGameFinished)
//        }
//    }
//}
