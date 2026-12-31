//
//  HomeView.swift
//  OP Games
//
//  Created by Joshua Balbi on 3/19/26.
//


import SwiftUI

struct HomeView: View {
    @EnvironmentObject var authVM: AuthViewModel
    @StateObject private var viewModel = HomeViewModel()

    private let featuredColumns = [
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12)
    ]

    private let progressColumns = [
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12)
    ]

    var body: some View {
        NavigationStack {
            ZStack {
                homeBackground

                GeometryReader { geo in
                    let verticalSpacing = geo.size.height < 760 ? 16.0 : 22.0
                    let topPadding = geo.size.height < 760 ? 8.0 : 18.0
                    let headerScale = geo.size.height < 760 ? 0.90 : 1.0

                    VStack(spacing: verticalSpacing) {
                        headerSection
                            .scaleEffect(headerScale)

                        featuredSection

                        progressSection

                        Spacer(minLength: 0)
                    }
                    .padding(.horizontal, 18)
                    .padding(.top, topPadding)
                    .padding(.bottom, 14)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    NavigationLink {
                        SettingsView()
                    } label: {
                        Image(systemName: "gearshape.fill")
                            .font(.system(size: 24, weight: .semibold))
                            .foregroundStyle(Color.yellow)
                    }
                }
            }
            .task {
                await viewModel.sync(with: authVM.user)
            }
            .onChange(of: authVM.user?.favoriteCharacterID) { _, _ in
                Task {
                    await viewModel.sync(with: authVM.user)
                }
            }
            .onChange(of: authVM.user?.id) { _, _ in
                Task {
                    await viewModel.sync(with: authVM.user)
                }
            }
        }
    }

    private var homeBackground: some View {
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

            PiratePatternOverlay()
                .ignoresSafeArea()
                .opacity(0.14)
        }
    }

    private var headerSection: some View {
        VStack(spacing: 12) {
            profileImageView

            VStack(spacing: 6) {
                Text(viewModel.username)
                    .font(.system(size: 30, weight: .heavy))
                    .foregroundStyle(.white)
                    .multilineTextAlignment(.center)
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)

                Text(viewModel.profileSummaryText)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(Color.white.opacity(0.78))
                    .multilineTextAlignment(.center)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 4)
    }

    private var profileImageView: some View {
        Group {
            if let imageURL = viewModel.profileImageURL,
               let url = URL(string: imageURL) {
                AsyncImage(url: url) { phase in
                    switch phase {
                    case .empty:
                        ZStack {
                            Circle()
                                .fill(Color.white.opacity(0.12))
                            ProgressView()
                        }
                    case .success(let image):
                        image
                            .resizable()
                            .scaledToFill()
                    case .failure:
                        defaultProfileImage
                    @unknown default:
                        defaultProfileImage
                    }
                }
            } else {
                defaultProfileImage
            }
        }
        .frame(width: 108, height: 108)
        .clipShape(Circle())
        .overlay(
            Circle()
                .stroke(Color.yellow.opacity(0.9), lineWidth: 3)
        )
        .shadow(color: .black.opacity(0.25), radius: 10, y: 5)
    }

    private var defaultProfileImage: some View {
        ZStack {
            Circle()
                .fill(Color.white.opacity(0.12))

            Circle()
                .fill(
                    LinearGradient(
                        colors: [
                            Color.white.opacity(0.08),
                            Color.black.opacity(0.10)
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )

            Image(systemName: "person.fill")
                .font(.system(size: 36, weight: .medium))
                .foregroundStyle(Color.white.opacity(0.78))
        }
    }

    private var featuredSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionHeader(title: "Play")

            LazyVGrid(columns: featuredColumns, spacing: 30) {
                ForEach(viewModel.featuredButtons) { button in
                    homeDestinationView(for: button) {
                        FeaturedGameCard(item: button)
                    }
                }
            }
        }
    }

    private var progressSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionHeader(title: "Your World")

            LazyVGrid(columns: progressColumns, spacing: 12) {
                ForEach(viewModel.progressButtons) { button in
                    homeDestinationView(for: button) {
                        SecondaryGameCard(item: button)
                    }
                }
            }
        }
    }

    private func sectionHeader(title: String) -> some View {
        HStack {
            Text(title)
                .font(.system(size: 20, weight: .bold))
                .foregroundStyle(.white)

            Spacer()
        }
        .padding(.horizontal, 2)
    }

    @ViewBuilder
    private func homeDestinationView<Content: View>(
        for button: HomeButtonItem,
        @ViewBuilder content: () -> Content
    ) -> some View {
        switch button.destination {
        case .bountyChallenge:
            NavigationLink {
                BountyChallengeView()
            } label: {
                content()
            }
            .buttonStyle(.plain)

        case .crewChallenge:
            NavigationLink {
                CrewChallengeView()
            } label: {
                content()
            }
            .buttonStyle(.plain)

        case .leaderboard:
            NavigationLink {
                LeaderboardView()
            } label: {
                content()
            }
            .buttonStyle(.plain)

        case .profile:
            NavigationLink {
                ProfileView()
            } label: {
                content()
            }
            .buttonStyle(.plain)

        case .friends:
            NavigationLink {
                FriendsView()
            } label: {
                content()
            }
            .buttonStyle(.plain)

        case .collections:
            NavigationLink {
                CollectionView(userId: authVM.user?.id ?? "")
            } label: {
                content()
            }
            .buttonStyle(.plain)

        case .connections, .bountySort, .trivia, .moreGamesSoon, .none:
            Button { } label: {
                content()
            }
            .buttonStyle(.plain)
        }
    }
}


struct FeaturedGameCard: View {
    let item: HomeButtonItem

    var body: some View {
        ZStack(alignment: .bottomLeading) {
            RoundedRectangle(cornerRadius: 22)
                .fill(
                    LinearGradient(
                        colors: item.destination == .moreGamesSoon
                        ? [
                            Color(red: 0.28, green: 0.28, blue: 0.36),
                            Color(red: 0.40, green: 0.40, blue: 0.48)
                        ]
                        : [
                            Color(red: 0.49, green: 0.20, blue: 0.72),
                            Color(red: 0.76, green: 0.38, blue: 0.86)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )

            RoundedRectangle(cornerRadius: 22)
                .stroke(Color.yellow.opacity(0.75), lineWidth: 2)

            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Image(systemName: item.systemImage)
                        .font(.system(size: 22, weight: .semibold))
                        .foregroundStyle(Color.yellow)

                    Spacer()

                    if let badge = item.badgeText {
                        Text(badge)
                            .font(.system(size: 11, weight: .bold))
                            .foregroundStyle(.white)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(Color.black.opacity(0.18))
                            .clipShape(Capsule())
                    }
                }

                Spacer()

                Text(item.title)
                    .font(.system(size: 20, weight: .heavy))
                    .foregroundStyle(.white)
                    .multilineTextAlignment(.leading)
                    .lineLimit(2)
                    .minimumScaleFactor(0.75)

                if let subtitle = item.subtitle {
                    Text(subtitle)
                        .font(.system(size: 12.5, weight: .medium))
                        .foregroundStyle(Color.white.opacity(0.82))
                        .lineLimit(2)
                }
            }
            .padding(14)
        }
        .frame(height: 114)
        .shadow(color: .black.opacity(0.20), radius: 8, y: 4)
    }
}

struct SecondaryGameCard: View {
    let item: HomeButtonItem

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 18)
                .fill(Color.white.opacity(0.10))

            RoundedRectangle(cornerRadius: 18)
                .stroke(Color.white.opacity(0.12), lineWidth: 1.5)

            VStack(spacing: 8) {
                Image(systemName: item.systemImage)
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundStyle(Color.yellow)

                Text(item.title)
                    .font(.system(size: 13, weight: .bold))
                    .foregroundStyle(.white)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                    .minimumScaleFactor(0.75)
            }
            .padding(.horizontal, 6)
            .padding(.vertical, 10)
        }
        .frame(height: 84)
    }
}

struct PiratePatternOverlay: View {
    var body: some View {
        GeometryReader { geo in
            let width = geo.size.width
            let height = geo.size.height

            ZStack {
                ForEach(0..<12, id: \.self) { index in
                    Image(systemName: index.isMultiple(of: 2) ? "sailboat.fill" : "trophy.fill")
                        .font(.system(size: 22))
                        .foregroundStyle(Color.white.opacity(0.10))
                        .position(
                            x: CGFloat((index * 73) % Int(max(width, 1))),
                            y: CGFloat((index * 121) % Int(max(height, 1)))
                        )
                }
            }
        }
    }
}
