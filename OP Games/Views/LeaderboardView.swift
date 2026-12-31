//
//  LeaderboardView 2.swift
//  OP Games
//
//  Created by Diego Balbi on 3/21/26.
//


//
//  BountyChallengeView.swift
//  OP Games
//
//  Created by Joshua Balbi on 3/19/26.
//


import SwiftUI

struct LeaderboardView: View {
    @StateObject private var viewModel = LeaderboardViewModel()

    var body: some View {
        ZStack {
            background

            VStack(spacing: 16) {
                titleSection
                gameTabs
                scopeTabs
                timeTabs
                leaderboardBody
            }
            .padding(.horizontal, 18)
            .padding(.top, 12)
            .padding(.bottom, 12)
        }
        .navigationTitle("Leaderboards")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    // future info popup
                } label: {
                    Image(systemName: "info.circle")
                        .foregroundStyle(Color.yellow)
                }
            }
        }
        .task {
            await viewModel.loadLeaderboard()
        }
        .onChange(of: viewModel.selectedGame) { _, _ in
            Task { await viewModel.loadLeaderboard() }
        }
        .onChange(of: viewModel.selectedScope) { _, _ in
            Task { await viewModel.loadLeaderboard() }
        }
        .onChange(of: viewModel.selectedTimeRange) { _, _ in
            Task { await viewModel.loadLeaderboard() }
        }
    }

    private var titleSection: some View {
        VStack(spacing: 4) {
            Text("Leaderboards")
                .font(.system(size: 30, weight: .heavy))
                .foregroundStyle(.white)

            Text("Compare your pirate legacy")
                .font(.system(size: 14, weight: .medium))
                .foregroundStyle(Color.white.opacity(0.75))
        }
    }

    private var gameTabs: some View {
        HStack(spacing: 10) {
            ForEach(LeaderboardGame.allCases) { game in
                leaderboardTab(
                    title: game.rawValue,
                    isSelected: viewModel.selectedGame == game
                ) {
                    viewModel.selectedGame = game
                }
            }
        }
    }

    private var scopeTabs: some View {
        HStack(spacing: 10) {
            ForEach(LeaderboardScope.allCases) { scope in
                leaderboardTab(
                    title: scope.rawValue,
                    isSelected: viewModel.selectedScope == scope
                ) {
                    viewModel.selectedScope = scope
                }
            }
        }
    }

    private var timeTabs: some View {
        HStack(spacing: 8) {
            ForEach(LeaderboardTimeRange.allCases) { range in
                smallTab(
                    title: range.rawValue,
                    isSelected: viewModel.selectedTimeRange == range
                ) {
                    viewModel.selectedTimeRange = range
                }
            }
        }
    }

    @ViewBuilder
    private var leaderboardBody: some View {
        if viewModel.isLoading {
            Spacer()
            ProgressView()
                .tint(.white)
            Spacer()
        } else if !viewModel.errorMessage.isEmpty {
            Spacer()
            Text(viewModel.errorMessage)
                .foregroundStyle(.white)
                .multilineTextAlignment(.center)
            Spacer()
        } else if viewModel.entries.isEmpty {
            Spacer()
            Text("No leaderboard entries yet.")
                .foregroundStyle(.white.opacity(0.8))
            Spacer()
        } else {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 12) {
                    ForEach(viewModel.entries) { entry in
                        leaderboardRow(entry)
                    }
                }
                .padding(.top, 4)
            }
        }
    }

    private func leaderboardRow(_ entry: LeaderboardEntry) -> some View {
        HStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(entry.isCurrentUser ? Color.purple : Color.indigo)

                if entry.rank == 1 {
                    Image(systemName: "crown.fill")
                        .foregroundStyle(Color.yellow)
                } else {
                    Text("#\(entry.rank)")
                        .font(.caption.bold())
                        .foregroundStyle(.white)
                }
            }
            .frame(width: 38, height: 38)

            Text(entry.username)
                .font(.system(size: 17, weight: .bold))
                .foregroundStyle(.white)
                .lineLimit(1)

            Spacer()

            Text(viewModel.formattedScore(for: entry))
                .font(.system(size: 16, weight: .bold))
                .foregroundStyle(entry.isCurrentUser ? Color.yellow : .white)
                .lineLimit(1)
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 18)
                .fill(entry.isCurrentUser ? Color.white.opacity(0.16) : Color.white.opacity(0.10))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 18)
                .stroke(entry.isCurrentUser ? Color.yellow.opacity(0.85) : Color.white.opacity(0.12), lineWidth: 1.5)
        )
    }

    private func leaderboardTab(title: String, isSelected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 16, weight: .bold))
                .foregroundStyle(isSelected ? .white : Color.white.opacity(0.82))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(
                            isSelected
                            ? LinearGradient(
                                colors: [
                                    Color(red: 0.49, green: 0.20, blue: 0.72),
                                    Color(red: 0.76, green: 0.38, blue: 0.86)
                                ],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                            : LinearGradient(
                                colors: [
                                    Color.white.opacity(0.10),
                                    Color.white.opacity(0.08)
                                ],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(isSelected ? Color.yellow.opacity(0.8) : Color.white.opacity(0.12), lineWidth: 1.5)
                )
        }
        .buttonStyle(.plain)
    }

    private func smallTab(title: String, isSelected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 13, weight: .bold))
                .foregroundStyle(isSelected ? .white : Color.white.opacity(0.82))
                .padding(.horizontal, 12)
                .padding(.vertical, 10)
                .frame(maxWidth: .infinity)
                .background(
                    RoundedRectangle(cornerRadius: 14)
                        .fill(isSelected ? Color.purple.opacity(0.85) : Color.white.opacity(0.08))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 14)
                        .stroke(isSelected ? Color.yellow.opacity(0.8) : Color.white.opacity(0.10), lineWidth: 1.2)
                )
        }
        .buttonStyle(.plain)
    }

    private var background: some View {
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

            RadialGradient(
                colors: [
                    Color.yellow.opacity(0.08),
                    .clear
                ],
                center: .top,
                startRadius: 20,
                endRadius: 380
            )
            .ignoresSafeArea()
        }
    }
}
