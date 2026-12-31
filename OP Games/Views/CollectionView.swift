//
//  CollectionView.swift
//  OP Games
//
//  Created by Diego Balbi on 3/25/26.
//


//import SwiftUI
//import FirebaseFirestore
//
//struct CollectionView: View {
//    let userId: String
//
//    @EnvironmentObject var authVM: AuthViewModel
//    @StateObject private var viewModel: CollectionViewModel
//
//    @State private var selectedRarity: RewardRarityFilter = .all
//    @State private var sortMode: CollectionSortMode = .newest
//    @State private var searchText = ""
//    @State private var selectedCharacter: CollectedRewardCharacter?
//
//    init(userId: String) {
//        self.userId = userId
//        _viewModel = StateObject(wrappedValue: CollectionViewModel(userId: userId))
//    }
//
//    private let columns = [
//        GridItem(.flexible(), spacing: 14),
//        GridItem(.flexible(), spacing: 14)
//    ]
//
//    private var filteredCharacters: [CollectedRewardCharacter] {
//        var items = viewModel.characters
//
//        if selectedRarity != .all {
//            items = items.filter { $0.rarity == selectedRarity.rawValue }
//        }
//
//        let q = searchText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
//        if !q.isEmpty {
//            items = items.filter { item in
//                let fullName = displayName(for: item).lowercased()
//                return fullName.contains(q) ||
//                sanitizeName(item.name).lowercased().contains(q) ||
//                sanitizeName(item.displayName).lowercased().contains(q)
//            }
//        }
//
//        switch sortMode {
//        case .newest:
//            items.sort { $0.acquiredAt > $1.acquiredAt }
//        case .oldest:
//            items.sort { $0.acquiredAt < $1.acquiredAt }
//        case .rarityHighToLow:
//            items.sort { $0.raritySortRank > $1.raritySortRank }
//        case .rarityLowToHigh:
//            items.sort { $0.raritySortRank < $1.raritySortRank }
//        case .nameAZ:
//            items.sort {
//                displayName(for: $0).localizedCaseInsensitiveCompare(displayName(for: $1)) == .orderedAscending
//            }
//        case .nameZA:
//            items.sort {
//                displayName(for: $0).localizedCaseInsensitiveCompare(displayName(for: $1)) == .orderedDescending
//            }
//        }
//
//        return items
//    }
//
//    var body: some View {
//        ZStack {
//            background
//
//            ScrollView {
//                VStack(spacing: 16) {
//                    headerCard
//                    filterBar
//
//                    if viewModel.isLoading {
//                        ProgressView("Loading collection...")
//                            .tint(.white)
//                            .foregroundStyle(.white)
//                            .padding(.top, 30)
//                    } else if let error = viewModel.errorMessage {
//                        Text(error)
//                            .foregroundColor(.red)
//                            .multilineTextAlignment(.center)
//                            .padding()
//                    } else if filteredCharacters.isEmpty {
//                        emptyState
//                    } else {
//                        LazyVGrid(columns: columns, spacing: 14) {
//                            ForEach(filteredCharacters) { character in
//                                collectionCard(character)
//                            }
//                        }
//                        .padding(.bottom, 20)
//                    }
//                }
//                .padding(.horizontal, 18)
//                .padding(.top, 12)
//                .padding(.bottom, 20)
//            }
//
//            if let reward = viewModel.latestReward {
//                RewardRevealOverlay(
//                    reward: reward,
//                    displayName: sanitizeName(reward.displayName.isEmpty ? reward.name : reward.displayName),
//                    rarityColor: rarityColor(reward.rarity),
//                    onDismiss: {
//                        withAnimation(.spring(response: 0.32, dampingFraction: 0.86)) {
//                            viewModel.dismissRewardReveal()
//                        }
//                    },
//                    onViewCharacter: {
//                        if let match = viewModel.characters.first(where: { $0.characterId == reward.characterId }) {
//                            selectedCharacter = match
//                        }
//                        withAnimation(.spring(response: 0.32, dampingFraction: 0.86)) {
//                            viewModel.dismissRewardReveal()
//                        }
//                    }
//                )
//                .transition(.opacity.combined(with: .scale(scale: 0.92)))
//                .zIndex(100)
//            }
//        }
//        .navigationTitle("Collection")
//        .navigationBarTitleDisplayMode(.inline)
//        .animation(.spring(response: 0.32, dampingFraction: 0.86), value: viewModel.latestReward?.characterId)
//        .alert("Reward", isPresented: Binding(
//            get: { viewModel.rewardMessage != nil },
//            set: { if !$0 { viewModel.rewardMessage = nil } }
//        )) {
//            Button("OK") { }
//        } message: {
//            Text(viewModel.rewardMessage ?? "")
//        }
//        .sheet(item: $selectedCharacter) { character in
//            CharacterCollectionDetailView(
//                character: character,
//                displayName: displayName(for: character)
//            )
//            .environmentObject(authVM)
//        }
//    }
//
//    private var background: some View {
//        ZStack {
//            LinearGradient(
//                colors: [
//                    Color(red: 0.10, green: 0.09, blue: 0.18),
//                    Color(red: 0.18, green: 0.10, blue: 0.28),
//                    Color(red: 0.10, green: 0.10, blue: 0.16)
//                ],
//                startPoint: .topLeading,
//                endPoint: .bottomTrailing
//            )
//            .ignoresSafeArea()
//
//            RadialGradient(
//                colors: [Color.yellow.opacity(0.08), .clear],
//                center: .top,
//                startRadius: 30,
//                endRadius: 380
//            )
//            .ignoresSafeArea()
//
//            PiratePatternOverlay()
//                .ignoresSafeArea()
//                .opacity(0.14)
//        }
//    }
//
//    private var headerCard: some View {
//        VStack(spacing: 10) {
//            Text("Character Vault")
//                .font(.system(size: 24, weight: .heavy))
//                .foregroundStyle(.white)
//
//            HStack(spacing: 14) {
//                statPill(title: "Collected", value: "\(viewModel.characters.count)")
//                statPill(title: "Coins", value: "\(viewModel.currentCoins)")
//            }
//
//            Button {
//                Task {
//                    await viewModel.claimReward()
//                }
//            } label: {
//                HStack(spacing: 8) {
//                    Image(systemName: "gift.fill")
//                    Text(viewModel.isClaimingReward ? "Claiming..." : "Claim Reward (5 Coins)")
//                }
//                .font(.system(size: 15, weight: .bold))
//                .foregroundStyle(.white)
//                .frame(maxWidth: .infinity)
//                .padding(.vertical, 12)
//                .background(
//                    LinearGradient(
//                        colors: [
//                            Color(red: 0.49, green: 0.20, blue: 0.72),
//                            Color(red: 0.76, green: 0.38, blue: 0.86)
//                        ],
//                        startPoint: .topLeading,
//                        endPoint: .bottomTrailing
//                    )
//                )
//                .clipShape(Capsule())
//                .overlay(
//                    Capsule()
//                        .stroke(Color.yellow.opacity(0.75), lineWidth: 1.5)
//                )
//            }
//            .buttonStyle(.plain)
//            .disabled(viewModel.isClaimingReward || viewModel.currentCoins < 5)
//            .opacity((viewModel.isClaimingReward || viewModel.currentCoins < 5) ? 0.65 : 1.0)
//
//            Text("Search only filters by character name.")
//                .font(.system(size: 12.5, weight: .medium))
//                .foregroundStyle(Color.white.opacity(0.76))
//                .multilineTextAlignment(.center)
//        }
//        .frame(maxWidth: .infinity)
//        .padding(.vertical, 18)
//        .padding(.horizontal, 14)
//        .background(
//            RoundedRectangle(cornerRadius: 22)
//                .fill(Color.white.opacity(0.10))
//        )
//        .overlay(
//            RoundedRectangle(cornerRadius: 22)
//                .stroke(Color.yellow.opacity(0.75), lineWidth: 1.5)
//        )
//    }
//
//    private func statPill(title: String, value: String) -> some View {
//        VStack(spacing: 2) {
//            Text(title)
//                .font(.system(size: 11, weight: .semibold))
//                .foregroundStyle(Color.white.opacity(0.72))
//            Text(value)
//                .font(.system(size: 16, weight: .bold))
//                .foregroundStyle(.yellow)
//        }
//        .padding(.horizontal, 14)
//        .padding(.vertical, 8)
//        .background(Color.white.opacity(0.08))
//        .clipShape(Capsule())
//    }
//
//    private var filterBar: some View {
//        VStack(spacing: 10) {
//            TextField("Search by character name", text: $searchText)
//                .textFieldStyle(.plain)
//                .foregroundStyle(.white)
//                .padding(.horizontal, 14)
//                .padding(.vertical, 12)
//                .background(
//                    RoundedRectangle(cornerRadius: 16)
//                        .fill(Color.white.opacity(0.10))
//                )
//                .overlay(
//                    RoundedRectangle(cornerRadius: 16)
//                        .stroke(Color.white.opacity(0.14), lineWidth: 1)
//                )
//
//            HStack(spacing: 10) {
//                Menu {
//                    ForEach(RewardRarityFilter.allCases) { rarity in
//                        Button(rarity.title) {
//                            selectedRarity = rarity
//                        }
//                    }
//                } label: {
//                    filterChip(
//                        title: selectedRarity.title,
//                        systemImage: "line.3.horizontal.decrease.circle"
//                    )
//                }
//                .buttonStyle(.plain)
//
//                Menu {
//                    ForEach(CollectionSortMode.allCases) { mode in
//                        Button(mode.title) {
//                            sortMode = mode
//                        }
//                    }
//                } label: {
//                    filterChip(
//                        title: sortMode.title,
//                        systemImage: "arrow.up.arrow.down.circle"
//                    )
//                }
//                .buttonStyle(.plain)
//            }
//            .zIndex(50)
//        }
//        .zIndex(50)
//    }
//
//    private func filterChip(title: String, systemImage: String) -> some View {
//        HStack(spacing: 6) {
//            Image(systemName: systemImage)
//            Text(title)
//                .lineLimit(1)
//            Image(systemName: "chevron.down")
//                .font(.caption2)
//        }
//        .font(.system(size: 13, weight: .semibold))
//        .foregroundStyle(.white)
//        .frame(maxWidth: .infinity)
//        .padding(.horizontal, 12)
//        .padding(.vertical, 10)
//        .background(
//            RoundedRectangle(cornerRadius: 14)
//                .fill(Color.white.opacity(0.10))
//        )
//        .overlay(
//            RoundedRectangle(cornerRadius: 14)
//                .stroke(Color.white.opacity(0.14), lineWidth: 1)
//        )
//        .contentShape(Rectangle())
//    }
//
//    private var emptyState: some View {
//        VStack(spacing: 10) {
//            Text("No characters match your filters")
//                .font(.system(size: 20, weight: .bold))
//                .foregroundStyle(.white)
//
//            Text("Try another name or claim a reward.")
//                .font(.system(size: 14, weight: .medium))
//                .foregroundStyle(Color.white.opacity(0.75))
//        }
//        .padding(.top, 40)
//    }
//
//    private func collectionCard(_ character: CollectedRewardCharacter) -> some View {
//        AnimatedCollectionCard(
//            character: character,
//            displayName: displayName(for: character),
//            rarityColor: rarityColor(character.rarity)
//        ) {
//            selectedCharacter = character
//        }
//    }
//
//    private func displayName(for character: CollectedRewardCharacter) -> String {
//        let candidates = [
//            character.masterCharacter?.identity.name,
//            character.masterCharacter?.identity.displayName,
//            character.displayName,
//            character.name
//        ]
//
//        for candidate in candidates {
//            let cleaned = sanitizeName(candidate ?? "")
//            if !cleaned.isEmpty {
//                return cleaned
//            }
//        }
//
//        return "Unknown Character"
//    }
//
//    private func sanitizeName(_ text: String) -> String {
//        text
//            .replacingOccurrences(of: ",", with: "")
//            .replacingOccurrences(of: "  ", with: " ")
//            .trimmingCharacters(in: .whitespacesAndNewlines)
//    }
//
//    private func rarityColor(_ rarity: String) -> Color {
//        switch rarity {
//        case "Mythic": return .orange
//        case "Legendary": return .yellow
//        case "Epic": return .purple
//        case "Rare": return .blue
//        case "Uncommon": return .green
//        default: return .gray
//        }
//    }
//}
//
//struct AnimatedCollectionCard: View {
//    let character: CollectedRewardCharacter
//    let displayName: String
//    let rarityColor: Color
//    let onTap: () -> Void
//
//    @State private var isPressed = false
//    @State private var glow = false
//    @State private var isTapLocked = false
//
//    var body: some View {
//        Button {
//            guard !isTapLocked else { return }
//
//            isTapLocked = true
//            isPressed = true
//
//            DispatchQueue.main.asyncAfter(deadline: .now() + 0.10) {
//                isPressed = false
//            }
//
//            DispatchQueue.main.asyncAfter(deadline: .now() + 0.18) {
//                onTap()
//            }
//
//            DispatchQueue.main.asyncAfter(deadline: .now() + 0.40) {
//                isTapLocked = false
//            }
//        } label: {
//            VStack(spacing: 10) {
//                AsyncImage(url: URL(string: character.shownImageUrl)) { phase in
//                    switch phase {
//                    case .empty:
//                        ZStack {
//                            Color.white.opacity(0.08)
//                            ProgressView()
//                        }
//                    case .success(let image):
//                        image
//                            .resizable()
//                            .scaledToFill()
//                    case .failure:
//                        ZStack {
//                            Color.white.opacity(0.08)
//                            Image(systemName: "person.crop.square")
//                                .font(.largeTitle)
//                                .foregroundColor(.white.opacity(0.6))
//                        }
//                    @unknown default:
//                        Color.white.opacity(0.08)
//                    }
//                }
//                .frame(height: 155)
//                .frame(maxWidth: .infinity)
//                .clipShape(RoundedRectangle(cornerRadius: 16))
//                .overlay(
//                    RoundedRectangle(cornerRadius: 16)
//                        .stroke(rarityColor.opacity(glow ? 1.0 : 0.70), lineWidth: glow ? 3.0 : 2.2)
//                        .shadow(color: rarityColor.opacity(glow ? 0.75 : 0.20), radius: glow ? 10 : 3)
//                )
//
//                VStack(spacing: 4) {
//                    Text(displayName)
//                        .font(.system(size: 15, weight: .bold))
//                        .foregroundStyle(.white)
//                        .multilineTextAlignment(.center)
//                        .lineLimit(2)
//                        .minimumScaleFactor(0.70)
//                        .frame(minHeight: 40)
//
//                    Text(character.rarity)
//                        .font(.system(size: 11, weight: .bold))
//                        .foregroundStyle(rarityColor)
//                        .padding(.horizontal, 8)
//                        .padding(.vertical, 4)
//                        .background(Color.black.opacity(0.18))
//                        .clipShape(Capsule())
//                }
//            }
//            .padding(10)
//            .background(
//                RoundedRectangle(cornerRadius: 20)
//                    .fill(Color.white.opacity(0.08))
//            )
//            .overlay(
//                RoundedRectangle(cornerRadius: 20)
//                    .stroke(Color.white.opacity(0.12), lineWidth: 1.1)
//            )
//            .scaleEffect(isPressed ? 0.965 : 1.0)
//            .animation(.spring(response: 0.22, dampingFraction: 0.65), value: isPressed)
//        }
//        .buttonStyle(.plain)
//        .onAppear {
//            withAnimation(.easeInOut(duration: 1.15).repeatForever(autoreverses: true)) {
//                glow = true
//            }
//        }
//    }
//}
//
//struct RewardRevealOverlay: View {
//    let reward: RewardService.RewardResult
//    let displayName: String
//    let rarityColor: Color
//    let onDismiss: () -> Void
//    let onViewCharacter: () -> Void
//
//    @State private var animateCard = false
//    @State private var animateGlow = false
//
//    var body: some View {
//        ZStack {
//            Color.black.opacity(0.45)
//                .ignoresSafeArea()
//                .onTapGesture {
//                    onDismiss()
//                }
//
//            VStack(spacing: 16) {
//                Text("Reward Unlocked")
//                    .font(.system(size: 28, weight: .heavy))
//                    .foregroundStyle(.white)
//
//                AsyncImage(url: URL(string: reward.imageUrl)) { phase in
//                    switch phase {
//                    case .empty:
//                        ZStack {
//                            RoundedRectangle(cornerRadius: 22)
//                                .fill(Color.white.opacity(0.08))
//                            ProgressView()
//                        }
//                    case .success(let image):
//                        image
//                            .resizable()
//                            .scaledToFill()
//                    case .failure:
//                        ZStack {
//                            RoundedRectangle(cornerRadius: 22)
//                                .fill(Color.white.opacity(0.08))
//                            Image(systemName: "person.crop.square")
//                                .font(.largeTitle)
//                                .foregroundColor(.white.opacity(0.6))
//                        }
//                    @unknown default:
//                        RoundedRectangle(cornerRadius: 22)
//                            .fill(Color.white.opacity(0.08))
//                    }
//                }
//                .frame(width: 220, height: 220)
//                .clipShape(RoundedRectangle(cornerRadius: 22))
//                .overlay(
//                    RoundedRectangle(cornerRadius: 22)
//                        .stroke(rarityColor.opacity(animateGlow ? 1.0 : 0.7), lineWidth: animateGlow ? 3.2 : 2.0)
//                        .shadow(color: rarityColor.opacity(animateGlow ? 0.8 : 0.25), radius: animateGlow ? 16 : 5)
//                )
//
//                VStack(spacing: 6) {
//                    Text(displayName)
//                        .font(.system(size: 30, weight: .heavy))
//                        .foregroundStyle(.white)
//                        .multilineTextAlignment(.center)
//
//                    Text(reward.rarity)
//                        .font(.system(size: 16, weight: .bold))
//                        .foregroundStyle(rarityColor)
//                }
//
//                HStack(spacing: 12) {
//                    Button("Close") {
//                        onDismiss()
//                    }
//                    .buttonStyle(.bordered)
//                    .tint(.yellow)
//
//                    Button("View Character") {
//                        onViewCharacter()
//                    }
//                    .buttonStyle(.borderedProminent)
//                    .tint(.purple)
//                }
//            }
//            .padding(.horizontal, 24)
//            .padding(.vertical, 26)
//            .frame(maxWidth: 350)
//            .background(
//                RoundedRectangle(cornerRadius: 28)
//                    .fill(
//                        LinearGradient(
//                            colors: [
//                                Color(red: 0.16, green: 0.12, blue: 0.27),
//                                Color(red: 0.20, green: 0.11, blue: 0.33),
//                                Color(red: 0.14, green: 0.12, blue: 0.24)
//                            ],
//                            startPoint: .topLeading,
//                            endPoint: .bottomTrailing
//                        )
//                    )
//            )
//            .overlay(
//                RoundedRectangle(cornerRadius: 28)
//                    .stroke(Color.yellow.opacity(0.75), lineWidth: 1.8)
//            )
//            .scaleEffect(animateCard ? 1.0 : 0.90)
//            .opacity(animateCard ? 1.0 : 0.0)
//            .onAppear {
//                withAnimation(.spring(response: 0.34, dampingFraction: 0.82)) {
//                    animateCard = true
//                }
//
//                withAnimation(.easeInOut(duration: 1.1).repeatForever(autoreverses: true)) {
//                    animateGlow = true
//                }
//            }
//        }
//    }
//}
//
//enum RewardRarityFilter: String, CaseIterable, Identifiable {
//    case all = "All"
//    case common = "Common"
//    case uncommon = "Uncommon"
//    case rare = "Rare"
//    case epic = "Epic"
//    case legendary = "Legendary"
//    case mythic = "Mythic"
//
//    var id: String { rawValue }
//    var title: String { rawValue }
//}
//
//enum CollectionSortMode: String, CaseIterable, Identifiable {
//    case newest
//    case oldest
//    case rarityHighToLow
//    case rarityLowToHigh
//    case nameAZ
//    case nameZA
//
//    var id: String { rawValue }
//
//    var title: String {
//        switch self {
//        case .newest: return "Newest"
//        case .oldest: return "Oldest"
//        case .rarityHighToLow: return "Rarity ↓"
//        case .rarityLowToHigh: return "Rarity ↑"
//        case .nameAZ: return "Name A–Z"
//        case .nameZA: return "Name Z–A"
//        }
//    }
//}
//
//struct CharacterCollectionDetailView: View {
//    let character: CollectedRewardCharacter
//    let displayName: String
//
//    @Environment(\.dismiss) private var dismiss
//    @EnvironmentObject var authVM: AuthViewModel
//
//    @State private var isSaving = false
//    @State private var showSavedAlert = false
//    @State private var saveErrorMessage: String?
//
//    var body: some View {
//        ZStack {
//            LinearGradient(
//                colors: [
//                    Color(red: 0.10, green: 0.09, blue: 0.18),
//                    Color(red: 0.18, green: 0.10, blue: 0.28),
//                    Color(red: 0.10, green: 0.10, blue: 0.16)
//                ],
//                startPoint: .topLeading,
//                endPoint: .bottomTrailing
//            )
//            .ignoresSafeArea()
//
//            VStack(spacing: 0) {
//                ScrollView {
//                    VStack(spacing: 18) {
//                        AsyncImage(url: URL(string: character.shownImageUrl)) { phase in
//                            switch phase {
//                            case .empty:
//                                ZStack {
//                                    Color.white.opacity(0.08)
//                                    ProgressView()
//                                }
//                            case .success(let image):
//                                image
//                                    .resizable()
//                                    .scaledToFit()
//                            case .failure:
//                                ZStack {
//                                    Color.white.opacity(0.08)
//                                    Image(systemName: "person.crop.square")
//                                        .font(.largeTitle)
//                                        .foregroundColor(.white.opacity(0.6))
//                                }
//                            @unknown default:
//                                Color.white.opacity(0.08)
//                            }
//                        }
//                        .frame(height: 320)
//                        .clipShape(RoundedRectangle(cornerRadius: 24))
//                        .overlay(
//                            RoundedRectangle(cornerRadius: 24)
//                                .stroke(Color.yellow.opacity(0.65), lineWidth: 2)
//                        )
//
//                        VStack(spacing: 8) {
//                            Text(displayName)
//                                .font(.system(size: 28, weight: .heavy))
//                                .foregroundStyle(.white)
//                                .multilineTextAlignment(.center)
//
//                            Text(character.rarity)
//                                .font(.system(size: 14, weight: .bold))
//                                .foregroundStyle(.yellow)
//                        }
//
//                        if let master = character.masterCharacter {
//                            CharacterInfoSection(master: master, displayName: displayName)
//                        }
//
//                        Text("Collected: \(formattedDate(character.acquiredAt))")
//                            .font(.system(size: 12.5, weight: .medium))
//                            .foregroundStyle(Color.white.opacity(0.72))
//                            .padding(.top, 4)
//                    }
//                    .padding(.horizontal, 20)
//                    .padding(.top, 20)
//                    .padding(.bottom, 20)
//                }
//
//                VStack {
//                    Button {
//                        Task {
//                            await setAsProfilePicture()
//                        }
//                    } label: {
//                        HStack(spacing: 8) {
//                            Image(systemName: "person.crop.circle.badge.checkmark")
//                            Text(isSaving ? "Saving..." : "Set as Profile Picture")
//                        }
//                        .font(.system(size: 15, weight: .bold))
//                        .foregroundStyle(.white)
//                        .frame(maxWidth: .infinity)
//                        .padding(.vertical, 12)
//                        .background(
//                            LinearGradient(
//                                colors: [
//                                    Color(red: 0.49, green: 0.20, blue: 0.72),
//                                    Color(red: 0.76, green: 0.38, blue: 0.86)
//                                ],
//                                startPoint: .topLeading,
//                                endPoint: .bottomTrailing
//                            )
//                        )
//                        .clipShape(Capsule())
//                        .overlay(
//                            Capsule()
//                                .stroke(Color.yellow.opacity(0.75), lineWidth: 1.5)
//                        )
//                    }
//                    .buttonStyle(.plain)
//                    .disabled(isSaving)
//                }
//                .padding(.horizontal, 20)
//                .padding(.top, 8)
//                .padding(.bottom, 22)
//                .background(
//                    LinearGradient(
//                        colors: [
//                            Color.clear,
//                            Color(red: 0.10, green: 0.09, blue: 0.18).opacity(0.85),
//                            Color(red: 0.10, green: 0.09, blue: 0.18)
//                        ],
//                        startPoint: .top,
//                        endPoint: .bottom
//                    )
//                )
//            }
//        }
//        .overlay(alignment: .topTrailing) {
//            Button {
//                dismiss()
//            } label: {
//                Image(systemName: "xmark.circle.fill")
//                    .font(.system(size: 28))
//                    .foregroundStyle(.white.opacity(0.9))
//                    .padding()
//            }
//        }
//        .alert("Profile Picture Updated", isPresented: $showSavedAlert) {
//            Button("Nice") {
//                dismiss()
//            }
//        } message: {
//            Text("\(displayName) is now your profile character.")
//        }
//        .alert("Error", isPresented: Binding(
//            get: { saveErrorMessage != nil },
//            set: { if !$0 { saveErrorMessage = nil } }
//        )) {
//            Button("OK") { }
//        } message: {
//            Text(saveErrorMessage ?? "")
//        }
//    }
//
//    private func setAsProfilePicture() async {
//        guard !isSaving else { return }
//        guard let uid = authVM.user?.id else {
//            saveErrorMessage = "No signed-in user found."
//            return
//        }
//
//        isSaving = true
//        defer { isSaving = false }
//
//        do {
//            let db = Firestore.firestore()
//            try await db.collection("users").document(uid).updateData([
//                "favoriteCharacterID": character.characterId
//            ])
//
//            await authVM.reloadCurrentUser()
//            showSavedAlert = true
//        } catch {
//            saveErrorMessage = error.localizedDescription
//        }
//    }
//
//    private func formattedDate(_ date: Date) -> String {
//        let formatter = DateFormatter()
//        formatter.dateStyle = .medium
//        formatter.timeStyle = .short
//        return formatter.string(from: date)
//    }
//}
//
//struct CharacterInfoSection: View {
//    let master: OPCharacter
//    let displayName: String
//
//    var body: some View {
//        let parsed = CharacterInfoParser.parse(from: master.profile.description ?? "", displayName: displayName)
//
//        VStack(spacing: 14) {
//            if !parsed.facts.isEmpty {
//                VStack(spacing: 10) {
//                    ForEach(parsed.facts, id: \.label) { fact in
//                        HStack(alignment: .top, spacing: 8) {
//                            Text(fact.label)
//                                .font(.system(size: 14, weight: .bold))
//                                .foregroundStyle(Color.yellow)
//                                .frame(width: 98, alignment: .leading)
//
//                            Text(fact.value)
//                                .font(.system(size: 14, weight: .medium))
//                                .foregroundStyle(.white.opacity(0.92))
//                                .frame(maxWidth: .infinity, alignment: .leading)
//                        }
//                    }
//                }
//                .padding(14)
//                .background(
//                    RoundedRectangle(cornerRadius: 18)
//                        .fill(Color.white.opacity(0.07))
//                )
//                .overlay(
//                    RoundedRectangle(cornerRadius: 18)
//                        .stroke(Color.white.opacity(0.10), lineWidth: 1)
//                )
//            }
//
//            let roleText = master.media.role.trimmingCharacters(in: .whitespacesAndNewlines)
//            if !roleText.isEmpty && parsed.facts.isEmpty {
//                Text(roleText)
//                    .font(.system(size: 14, weight: .semibold))
//                    .foregroundStyle(Color.white.opacity(0.80))
//            }
//
//            if !parsed.description.isEmpty {
//                VStack(alignment: .leading, spacing: 10) {
//                    Text("About")
//                        .font(.system(size: 16, weight: .bold))
//                        .foregroundStyle(Color.yellow)
//
//                    Text(parsed.description)
//                        .font(.system(size: 15, weight: .medium))
//                        .foregroundStyle(.white.opacity(0.92))
//                        .multilineTextAlignment(.leading)
//                        .lineSpacing(3)
//                        .frame(maxWidth: .infinity, alignment: .leading)
//                }
//                .padding(14)
//                .background(
//                    RoundedRectangle(cornerRadius: 18)
//                        .fill(Color.white.opacity(0.07))
//                )
//                .overlay(
//                    RoundedRectangle(cornerRadius: 18)
//                        .stroke(Color.white.opacity(0.10), lineWidth: 1)
//                )
//            }
//
//            if !master.classification.tags.isEmpty {
//                FlexibleTagWrap(tags: master.classification.tags)
//            }
//        }
//    }
//}
//
//enum CharacterInfoParser {
//    struct FactRow {
//        let label: String
//        let value: String
//    }
//
//    private static let factOrder: [(key: String, label: String)] = [
//        ("Height", "Height"),
//        ("Affiliation", "Affiliation"),
//        ("Position", "Position"),
//        ("Devil Fruit", "Devil Fruit"),
//        ("Bounty", "Bounty"),
//        ("Birthday", "Birthday"),
//        ("Age", "Age"),
//        ("Debut", "Debut")
//    ]
//
//    static func parse(from raw: String, displayName: String) -> (facts: [FactRow], description: String) {
//        let normalized = normalize(raw)
//        guard !normalized.isEmpty else { return ([], "") }
//
//        let occurrences = findOccurrences(in: normalized)
//        guard !occurrences.isEmpty else {
//            return ([], cleanupParagraph(normalized))
//        }
//
//        var facts: [FactRow] = []
//        var descriptionFragments: [String] = []
//
//        for index in occurrences.indices {
//            let current = occurrences[index]
//            let valueStart = current.range.upperBound
//            let valueEnd = index < occurrences.count - 1 ? occurrences[index + 1].range.lowerBound : normalized.endIndex
//
//            var value = String(normalized[valueStart..<valueEnd])
//            value = cleanFactText(value)
//
//            let split = splitTrailingDescription(from: value, displayName: displayName, label: current.label)
//            let mainValue = split.fact
//            let trailingDescription = split.trailing
//
//            if !mainValue.isEmpty {
//                let displayLabel = factOrder.first(where: { $0.key == current.label })?.label ?? current.label
//                if let existingIndex = facts.firstIndex(where: { $0.label == "Devil Fruit" && displayLabel == "Devil Fruit Type" }) {
//                    let combined = facts[existingIndex].value + " • " + mainValue
//                    facts[existingIndex] = FactRow(label: "Devil Fruit", value: combined)
//                } else if displayLabel == "Devil Fruit Type",
//                          let devilIndex = facts.firstIndex(where: { $0.label == "Devil Fruit" }) {
//                    let combined = facts[devilIndex].value + " • Type: " + mainValue
//                    facts[devilIndex] = FactRow(label: "Devil Fruit", value: combined)
//                } else {
//                    facts.append(FactRow(label: displayLabel, value: mainValue))
//                }
//            }
//
//            if !trailingDescription.isEmpty {
//                descriptionFragments.append(trailingDescription)
//            }
//        }
//
//        let finalDescription = cleanupParagraph(descriptionFragments.joined(separator: " "))
//        return (facts, finalDescription)
//    }
//
//    private struct Occurrence {
//        let label: String
//        let range: Range<String.Index>
//    }
//
//    private static func normalize(_ text: String) -> String {
//        text
//            .replacingOccurrences(of: "__", with: "")
//            .replacingOccurrences(of: "~!", with: "")
//            .replacingOccurrences(of: "!~", with: "")
//            .replacingOccurrences(of: "[", with: "")
//            .replacingOccurrences(of: "]", with: "")
//            .replacingOccurrences(of: "\r", with: " ")
//            .replacingOccurrences(of: "\n", with: " ")
//            .replacingOccurrences(of: "•", with: " • ")
//            .replacingOccurrences(of: "  ", with: " ")
//            .trimmingCharacters(in: .whitespacesAndNewlines)
//    }
//
//    private static func findOccurrences(in text: String) -> [Occurrence] {
//        let searchableLabels = [
//            "Height",
//            "Affiliation",
//            "Position",
//            "Devil Fruit Type",
//            "Devil Fruit",
//            "Bounty",
//            "Birthday",
//            "Age",
//            "Debut"
//        ]
//
//        var found: [Occurrence] = []
//
//        for label in searchableLabels {
//            var searchStart = text.startIndex
//
//            while searchStart < text.endIndex,
//                  let range = text.range(of: "\(label):", range: searchStart..<text.endIndex) {
//                found.append(Occurrence(label: label, range: range))
//                searchStart = range.upperBound
//            }
//        }
//
//        return found.sorted { $0.range.lowerBound < $1.range.lowerBound }
//    }
//
//    private static func cleanFactText(_ value: String) -> String {
//        value
//            .replacingOccurrences(of: "  ", with: " ")
//            .trimmingCharacters(in: .whitespacesAndNewlines.union(.punctuationCharacters.subtracting(CharacterSet(charactersIn: "½"))) )
//    }
//
//    private static func splitTrailingDescription(from value: String, displayName: String, label: String) -> (fact: String, trailing: String) {
//        guard !value.isEmpty else { return ("", "") }
//
//        let separators = buildSeparators(displayName: displayName, label: label)
//
//        var splitIndex: String.Index?
//
//        for separator in separators {
//            if let range = value.range(of: separator), range.lowerBound > value.startIndex {
//                if splitIndex == nil || range.lowerBound < splitIndex! {
//                    splitIndex = range.lowerBound
//                }
//            }
//        }
//
//        if splitIndex == nil, let periodRange = value.range(of: ". "), periodRange.lowerBound > value.startIndex {
//            splitIndex = periodRange.lowerBound
//        }
//
//        guard let index = splitIndex else {
//            return (value, "")
//        }
//
//        let fact = String(value[..<index]).trimmingCharacters(in: .whitespacesAndNewlines.union(.punctuationCharacters))
//        let trailing = String(value[index...]).trimmingCharacters(in: .whitespacesAndNewlines.union(.punctuationCharacters))
//
//        return (fact, trailing)
//    }
//
//    private static func buildSeparators(displayName: String, label: String) -> [String] {
//        let cleanName = displayName.trimmingCharacters(in: .whitespacesAndNewlines)
//        var separators = [
//            " \(cleanName) ",
//            "\(cleanName) is ",
//            ". He ",
//            ". She ",
//            ". They ",
//            ". Overall",
//            ". However",
//            ". Furthermore",
//            ". Due to",
//            ". According to"
//        ]
//
//        if label == "Bounty" {
//            separators.append(" is ")
//        }
//
//        return separators
//    }
//
//    private static func cleanupParagraph(_ text: String) -> String {
//        text
//            .replacingOccurrences(of: "  ", with: " ")
//            .replacingOccurrences(of: ". .", with: ".")
//            .replacingOccurrences(of: " .", with: ".")
//            .trimmingCharacters(in: .whitespacesAndNewlines.union(.punctuationCharacters))
//    }
//}
//
//struct FlexibleTagWrap: View {
//    let tags: [String]
//
//    var body: some View {
//        VStack(spacing: 8) {
//            ForEach(chunked(tags, size: 3), id: \.self) { row in
//                HStack(spacing: 8) {
//                    ForEach(row, id: \.self) { tag in
//                        Text(tag)
//                            .font(.system(size: 12, weight: .semibold))
//                            .foregroundStyle(.white)
//                            .padding(.horizontal, 10)
//                            .padding(.vertical, 6)
//                            .background(Color.white.opacity(0.10))
//                            .clipShape(Capsule())
//                    }
//                }
//            }
//        }
//    }
//
//    private func chunked(_ array: [String], size: Int) -> [[String]] {
//        stride(from: 0, to: array.count, by: size).map {
//            Array(array[$0..<min($0 + size, array.count)])
//        }
//    }
//}
//
////
////  CollectionView.swift
////  OP Games
////

import SwiftUI
import FirebaseFirestore

struct CollectionView: View {
    let userId: String

    @EnvironmentObject var authVM: AuthViewModel
    @StateObject private var viewModel: CollectionViewModel

    @State private var selectedRarity: RewardRarityFilter = .all
    @State private var sortMode: CollectionSortMode = .newest
    @State private var searchText = ""
    @State private var selectedCharacter: CollectedRewardCharacter?

    init(userId: String) {
        self.userId = userId
        _viewModel = StateObject(wrappedValue: CollectionViewModel(userId: userId))
    }

    private let columns = [
        GridItem(.flexible(), spacing: 14),
        GridItem(.flexible(), spacing: 14)
    ]

    private var filteredCharacters: [CollectedRewardCharacter] {
        var items = viewModel.characters

        if selectedRarity != .all {
            items = items.filter { $0.rarity == selectedRarity.rawValue }
        }

        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        if !query.isEmpty {
            items = items.filter { item in
                let name = displayName(for: item).lowercased()
                return name.contains(query)
            }
        }

        switch sortMode {
        case .newest:
            items.sort { $0.acquiredAt > $1.acquiredAt }
        case .oldest:
            items.sort { $0.acquiredAt < $1.acquiredAt }
        case .rarityHighToLow:
            items.sort { $0.raritySortRank > $1.raritySortRank }
        case .rarityLowToHigh:
            items.sort { $0.raritySortRank < $1.raritySortRank }
        case .nameAZ:
            items.sort {
                displayName(for: $0).localizedCaseInsensitiveCompare(displayName(for: $1)) == .orderedAscending
            }
        case .nameZA:
            items.sort {
                displayName(for: $0).localizedCaseInsensitiveCompare(displayName(for: $1)) == .orderedDescending
            }
        }

        return items
    }

    var body: some View {
        ZStack {
            background

            ScrollView {
                VStack(spacing: 16) {
                    headerCard
                    filterBar

                    if viewModel.isLoading {
                        ProgressView("Loading collection...")
                            .tint(.white)
                            .foregroundStyle(.white)
                            .padding(.top, 30)
                    } else if let error = viewModel.errorMessage {
                        Text(error)
                            .foregroundColor(.red)
                            .multilineTextAlignment(.center)
                            .padding()
                    } else if filteredCharacters.isEmpty {
                        emptyState
                    } else {
                        LazyVGrid(columns: columns, spacing: 14) {
                            ForEach(filteredCharacters) { character in
                                collectionCard(character)
                            }
                        }
                        .padding(.bottom, 20)
                    }
                }
                .padding(.horizontal, 18)
                .padding(.top, 12)
                .padding(.bottom, 20)
            }

            if let reward = viewModel.latestReward {
                RewardRevealOverlay(
                    reward: reward,
                    displayName: rewardDisplayName(from: reward),
                    rarityColor: rarityColor(reward.rarity),
                    onDismiss: {
                        withAnimation(.spring(response: 0.32, dampingFraction: 0.86)) {
                            viewModel.dismissRewardReveal()
                        }
                    },
                    onViewCharacter: {
                        if let match = viewModel.characters.first(where: { $0.characterId == reward.characterId }) {
                            selectedCharacter = match
                        }
                        withAnimation(.spring(response: 0.32, dampingFraction: 0.86)) {
                            viewModel.dismissRewardReveal()
                        }
                    }
                )
                .transition(.opacity.combined(with: .scale(scale: 0.92)))
                .zIndex(100)
            }
        }
        .navigationTitle("Collection")
        .navigationBarTitleDisplayMode(.inline)
        .animation(.spring(response: 0.32, dampingFraction: 0.86), value: viewModel.latestReward?.characterId)
        .alert("Reward", isPresented: Binding(
            get: { viewModel.rewardMessage != nil },
            set: { if !$0 { viewModel.rewardMessage = nil } }
        )) {
            Button("OK") { }
        } message: {
            Text(viewModel.rewardMessage ?? "")
        }
        .sheet(item: $selectedCharacter) { character in
            CharacterCollectionDetailView(
                character: character,
                displayName: displayName(for: character)
            )
            .environmentObject(authVM)
        }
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
                colors: [Color.yellow.opacity(0.08), .clear],
                center: .top,
                startRadius: 30,
                endRadius: 380
            )
            .ignoresSafeArea()

            PiratePatternOverlay()
                .ignoresSafeArea()
                .opacity(0.14)
        }
    }

    private var headerCard: some View {
        VStack(spacing: 10) {
            Text("Character Vault")
                .font(.system(size: 24, weight: .heavy))
                .foregroundStyle(.white)

            HStack(spacing: 14) {
                statPill(title: "Collected", value: "\(viewModel.characters.count)")
                statPill(title: "Coins", value: "\(viewModel.currentCoins)")
            }

            Button {
                Task {
                    await viewModel.claimReward()
                }
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: "gift.fill")
                    Text(viewModel.isClaimingReward ? "Claiming..." : "Claim Reward (5 Coins)")
                }
                .font(.system(size: 15, weight: .bold))
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background(
                    LinearGradient(
                        colors: [
                            Color(red: 0.49, green: 0.20, blue: 0.72),
                            Color(red: 0.76, green: 0.38, blue: 0.86)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .clipShape(Capsule())
                .overlay(
                    Capsule()
                        .stroke(Color.yellow.opacity(0.75), lineWidth: 1.5)
                )
            }
            .buttonStyle(.plain)
            .disabled(viewModel.isClaimingReward || viewModel.currentCoins < 5)
            .opacity((viewModel.isClaimingReward || viewModel.currentCoins < 5) ? 0.65 : 1.0)

            Text("Search only filters by character name.")
                .font(.system(size: 12.5, weight: .medium))
                .foregroundStyle(Color.white.opacity(0.76))
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 18)
        .padding(.horizontal, 14)
        .background(
            RoundedRectangle(cornerRadius: 22)
                .fill(Color.white.opacity(0.10))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 22)
                .stroke(Color.yellow.opacity(0.75), lineWidth: 1.5)
        )
    }

    private func statPill(title: String, value: String) -> some View {
        VStack(spacing: 2) {
            Text(title)
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(Color.white.opacity(0.72))
            Text(value)
                .font(.system(size: 16, weight: .bold))
                .foregroundStyle(.yellow)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 8)
        .background(Color.white.opacity(0.08))
        .clipShape(Capsule())
    }

    private var filterBar: some View {
        VStack(spacing: 10) {
            TextField("Search by character name", text: $searchText)
                .textFieldStyle(.plain)
                .foregroundStyle(.white)
                .padding(.horizontal, 14)
                .padding(.vertical, 12)
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(Color.white.opacity(0.10))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(Color.white.opacity(0.14), lineWidth: 1)
                )

            HStack(spacing: 10) {
                Menu {
                    ForEach(RewardRarityFilter.allCases) { rarity in
                        Button(rarity.title) {
                            selectedRarity = rarity
                        }
                    }
                } label: {
                    filterChip(
                        title: selectedRarity.title,
                        systemImage: "line.3.horizontal.decrease.circle"
                    )
                }
                .buttonStyle(.plain)

                Menu {
                    ForEach(CollectionSortMode.allCases) { mode in
                        Button(mode.title) {
                            sortMode = mode
                        }
                    }
                } label: {
                    filterChip(
                        title: sortMode.title,
                        systemImage: "arrow.up.arrow.down.circle"
                    )
                }
                .buttonStyle(.plain)
            }
            .zIndex(50)
        }
        .zIndex(50)
    }

    private func filterChip(title: String, systemImage: String) -> some View {
        HStack(spacing: 6) {
            Image(systemName: systemImage)
            Text(title)
                .lineLimit(1)
            Image(systemName: "chevron.down")
                .font(.caption2)
        }
        .font(.system(size: 13, weight: .semibold))
        .foregroundStyle(.white)
        .frame(maxWidth: .infinity)
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(Color.white.opacity(0.10))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(Color.white.opacity(0.14), lineWidth: 1)
        )
        .contentShape(Rectangle())
    }

    private var emptyState: some View {
        VStack(spacing: 10) {
            Text("No characters match your filters")
                .font(.system(size: 20, weight: .bold))
                .foregroundStyle(.white)

            Text("Try another name or claim a reward.")
                .font(.system(size: 14, weight: .medium))
                .foregroundStyle(Color.white.opacity(0.75))
        }
        .padding(.top, 40)
    }

    private func collectionCard(_ character: CollectedRewardCharacter) -> some View {
        AnimatedCollectionCard(
            character: character,
            displayName: displayName(for: character),
            rarityColor: rarityColor(character.rarity)
        ) {
            selectedCharacter = character
        }
    }

    private func displayName(for character: CollectedRewardCharacter) -> String {
        let candidates = [
            character.masterCharacter?.identity.name,
            character.masterCharacter?.identity.displayName,
            character.displayName,
            character.name
        ]

        for candidate in candidates {
            let cleaned = sanitizeName(candidate ?? "")
            if !cleaned.isEmpty {
                return cleaned
            }
        }

        return "Unknown Character"
    }

    private func rewardDisplayName(from reward: RewardService.RewardResult) -> String {
        let primary = sanitizeName(reward.name)
        if !primary.isEmpty {
            return primary
        }

        let fallback = sanitizeName(reward.displayName)
        return fallback.isEmpty ? "Unknown Character" : fallback
    }

    private func sanitizeName(_ text: String) -> String {
        text
            .replacingOccurrences(of: ",", with: "")
            .replacingOccurrences(of: "  ", with: " ")
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private func rarityColor(_ rarity: String) -> Color {
        switch rarity {
        case "Mythic": return .orange
        case "Legendary": return .yellow
        case "Epic": return .purple
        case "Rare": return .blue
        case "Uncommon": return .green
        default: return .gray
        }
    }
}

struct AnimatedCollectionCard: View {
    let character: CollectedRewardCharacter
    let displayName: String
    let rarityColor: Color
    let onTap: () -> Void

    @State private var isPressed = false
    @State private var glow = false
    @State private var isTapLocked = false

    var body: some View {
        Button {
            guard !isTapLocked else { return }

            isTapLocked = true
            isPressed = true

            DispatchQueue.main.asyncAfter(deadline: .now() + 0.10) {
                isPressed = false
            }

            DispatchQueue.main.asyncAfter(deadline: .now() + 0.18) {
                onTap()
            }

            DispatchQueue.main.asyncAfter(deadline: .now() + 0.40) {
                isTapLocked = false
            }
        } label: {
            VStack(spacing: 10) {
                AsyncImage(url: URL(string: character.shownImageUrl)) { phase in
                    switch phase {
                    case .empty:
                        ZStack {
                            Color.white.opacity(0.08)
                            ProgressView()
                        }
                    case .success(let image):
                        image
                            .resizable()
                            .scaledToFill()
                    case .failure:
                        ZStack {
                            Color.white.opacity(0.08)
                            Image(systemName: "person.crop.square")
                                .font(.largeTitle)
                                .foregroundColor(.white.opacity(0.6))
                        }
                    @unknown default:
                        Color.white.opacity(0.08)
                    }
                }
                .frame(height: 155)
                .frame(maxWidth: .infinity)
                .clipShape(RoundedRectangle(cornerRadius: 16))
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(rarityColor.opacity(glow ? 1.0 : 0.70), lineWidth: glow ? 3.0 : 2.2)
                        .shadow(color: rarityColor.opacity(glow ? 0.75 : 0.20), radius: glow ? 10 : 3)
                )

                VStack(spacing: 4) {
                    Text(displayName)
                        .font(.system(size: 15, weight: .bold))
                        .foregroundStyle(.white)
                        .multilineTextAlignment(.center)
                        .lineLimit(2)
                        .minimumScaleFactor(0.70)
                        .frame(minHeight: 40)

                    Text(character.rarity)
                        .font(.system(size: 11, weight: .bold))
                        .foregroundStyle(rarityColor)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Color.black.opacity(0.18))
                        .clipShape(Capsule())
                }
            }
            .padding(10)
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(Color.white.opacity(0.08))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 20)
                    .stroke(Color.white.opacity(0.12), lineWidth: 1.1)
            )
            .scaleEffect(isPressed ? 0.965 : 1.0)
            .animation(.spring(response: 0.22, dampingFraction: 0.65), value: isPressed)
        }
        .buttonStyle(.plain)
        .onAppear {
            withAnimation(.easeInOut(duration: 1.15).repeatForever(autoreverses: true)) {
                glow = true
            }
        }
    }
}

struct RewardRevealOverlay: View {
    let reward: RewardService.RewardResult
    let displayName: String
    let rarityColor: Color
    let onDismiss: () -> Void
    let onViewCharacter: () -> Void

    @State private var animateCard = false
    @State private var animateGlow = false

    var body: some View {
        ZStack {
            Color.black.opacity(0.45)
                .ignoresSafeArea()
                .onTapGesture {
                    onDismiss()
                }

            VStack(spacing: 16) {
                Text("Reward Unlocked")
                    .font(.system(size: 28, weight: .heavy))
                    .foregroundStyle(.white)

                AsyncImage(url: URL(string: reward.imageUrl)) { phase in
                    switch phase {
                    case .empty:
                        ZStack {
                            RoundedRectangle(cornerRadius: 22)
                                .fill(Color.white.opacity(0.08))
                            ProgressView()
                        }
                    case .success(let image):
                        image
                            .resizable()
                            .scaledToFill()
                    case .failure:
                        ZStack {
                            RoundedRectangle(cornerRadius: 22)
                                .fill(Color.white.opacity(0.08))
                            Image(systemName: "person.crop.square")
                                .font(.largeTitle)
                                .foregroundColor(.white.opacity(0.6))
                        }
                    @unknown default:
                        RoundedRectangle(cornerRadius: 22)
                            .fill(Color.white.opacity(0.08))
                    }
                }
                .frame(width: 220, height: 220)
                .clipShape(RoundedRectangle(cornerRadius: 22))
                .overlay(
                    RoundedRectangle(cornerRadius: 22)
                        .stroke(rarityColor.opacity(animateGlow ? 1.0 : 0.7), lineWidth: animateGlow ? 3.2 : 2.0)
                        .shadow(color: rarityColor.opacity(animateGlow ? 0.8 : 0.25), radius: animateGlow ? 16 : 5)
                )

                VStack(spacing: 6) {
                    Text(displayName)
                        .font(.system(size: 30, weight: .heavy))
                        .foregroundStyle(.white)
                        .multilineTextAlignment(.center)

                    Text(reward.rarity)
                        .font(.system(size: 16, weight: .bold))
                        .foregroundStyle(rarityColor)
                }

                HStack(spacing: 12) {
                    Button("Close") {
                        onDismiss()
                    }
                    .buttonStyle(.bordered)
                    .tint(.yellow)

                    Button("View Character") {
                        onViewCharacter()
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.purple)
                }
            }
            .padding(.horizontal, 24)
            .padding(.vertical, 26)
            .frame(maxWidth: 350)
            .background(
                RoundedRectangle(cornerRadius: 28)
                    .fill(
                        LinearGradient(
                            colors: [
                                Color(red: 0.16, green: 0.12, blue: 0.27),
                                Color(red: 0.20, green: 0.11, blue: 0.33),
                                Color(red: 0.14, green: 0.12, blue: 0.24)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
            )
            .overlay(
                RoundedRectangle(cornerRadius: 28)
                    .stroke(Color.yellow.opacity(0.75), lineWidth: 1.8)
            )
            .scaleEffect(animateCard ? 1.0 : 0.90)
            .opacity(animateCard ? 1.0 : 0.0)
            .onAppear {
                withAnimation(.spring(response: 0.34, dampingFraction: 0.82)) {
                    animateCard = true
                }

                withAnimation(.easeInOut(duration: 1.1).repeatForever(autoreverses: true)) {
                    animateGlow = true
                }
            }
        }
    }
}

enum RewardRarityFilter: String, CaseIterable, Identifiable {
    case all = "All"
    case common = "Common"
    case uncommon = "Uncommon"
    case rare = "Rare"
    case epic = "Epic"
    case legendary = "Legendary"
    case mythic = "Mythic"

    var id: String { rawValue }
    var title: String { rawValue }
}

enum CollectionSortMode: String, CaseIterable, Identifiable {
    case newest
    case oldest
    case rarityHighToLow
    case rarityLowToHigh
    case nameAZ
    case nameZA

    var id: String { rawValue }

    var title: String {
        switch self {
        case .newest: return "Newest"
        case .oldest: return "Oldest"
        case .rarityHighToLow: return "Rarity ↓"
        case .rarityLowToHigh: return "Rarity ↑"
        case .nameAZ: return "Name A–Z"
        case .nameZA: return "Name Z–A"
        }
    }
}

struct CharacterCollectionDetailView: View {
    let character: CollectedRewardCharacter
    let displayName: String

    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var authVM: AuthViewModel

    @State private var isSaving = false
    @State private var showSavedAlert = false
    @State private var saveErrorMessage: String?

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

            VStack(spacing: 0) {
                ScrollView {
                    VStack(spacing: 18) {
                        AsyncImage(url: URL(string: character.shownImageUrl)) { phase in
                            switch phase {
                            case .empty:
                                ZStack {
                                    Color.white.opacity(0.08)
                                    ProgressView()
                                }
                            case .success(let image):
                                image
                                    .resizable()
                                    .scaledToFit()
                            case .failure:
                                ZStack {
                                    Color.white.opacity(0.08)
                                    Image(systemName: "person.crop.square")
                                        .font(.largeTitle)
                                        .foregroundColor(.white.opacity(0.6))
                                }
                            @unknown default:
                                Color.white.opacity(0.08)
                            }
                        }
                        .frame(height: 320)
                        .clipShape(RoundedRectangle(cornerRadius: 24))
                        .overlay(
                            RoundedRectangle(cornerRadius: 24)
                                .stroke(Color.yellow.opacity(0.65), lineWidth: 2)
                        )

                        VStack(spacing: 8) {
                            Text(displayName)
                                .font(.system(size: 28, weight: .heavy))
                                .foregroundStyle(.white)
                                .multilineTextAlignment(.center)

                            Text(character.rarity)
                                .font(.system(size: 14, weight: .bold))
                                .foregroundStyle(.yellow)
                        }

                        if let master = character.masterCharacter {
                            CharacterInfoSection(master: master, displayName: displayName)
                        }

                        Text("Collected: \(formattedDate(character.acquiredAt))")
                            .font(.system(size: 12.5, weight: .medium))
                            .foregroundStyle(Color.white.opacity(0.72))
                            .padding(.top, 4)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 20)
                    .padding(.bottom, 20)
                }

                VStack {
                    Button {
                        Task {
                            await setAsProfilePicture()
                        }
                    } label: {
                        HStack(spacing: 8) {
                            Image(systemName: "person.crop.circle.badge.checkmark")
                            Text(isSaving ? "Saving..." : "Set as Profile Picture")
                        }
                        .font(.system(size: 15, weight: .bold))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(
                            LinearGradient(
                                colors: [
                                    Color(red: 0.49, green: 0.20, blue: 0.72),
                                    Color(red: 0.76, green: 0.38, blue: 0.86)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .clipShape(Capsule())
                        .overlay(
                            Capsule()
                                .stroke(Color.yellow.opacity(0.75), lineWidth: 1.5)
                        )
                    }
                    .buttonStyle(.plain)
                    .disabled(isSaving)
                }
                .padding(.horizontal, 20)
                .padding(.top, 8)
                .padding(.bottom, 22)
                .background(
                    LinearGradient(
                        colors: [
                            Color.clear,
                            Color(red: 0.10, green: 0.09, blue: 0.18).opacity(0.85),
                            Color(red: 0.10, green: 0.09, blue: 0.18)
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
            }
        }
        .overlay(alignment: .topTrailing) {
            Button {
                dismiss()
            } label: {
                Image(systemName: "xmark.circle.fill")
                    .font(.system(size: 28))
                    .foregroundStyle(.white.opacity(0.9))
                    .padding()
            }
        }
        .alert("Profile Picture Updated", isPresented: $showSavedAlert) {
            Button("Nice") {
                dismiss()
            }
        } message: {
            Text("\(displayName) is now your profile character.")
        }
        .alert("Error", isPresented: Binding(
            get: { saveErrorMessage != nil },
            set: { if !$0 { saveErrorMessage = nil } }
        )) {
            Button("OK") { }
        } message: {
            Text(saveErrorMessage ?? "")
        }
    }

    private func setAsProfilePicture() async {
        guard !isSaving else { return }
        guard let uid = authVM.user?.id else {
            saveErrorMessage = "No signed-in user found."
            return
        }

        isSaving = true
        defer { isSaving = false }

        do {
            let db = Firestore.firestore()
            try await db.collection("users").document(uid).updateData([
                "favoriteCharacterID": character.characterId
            ])

            await authVM.reloadCurrentUser()
            showSavedAlert = true
        } catch {
            saveErrorMessage = error.localizedDescription
        }
    }

    private func formattedDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }
}

struct CharacterInfoSection: View {
    let master: OPCharacter
    let displayName: String

    var body: some View {
        let parsed = CharacterInfoParser.parse(from: master.profile.description ?? "", displayName: displayName)

        VStack(spacing: 14) {
            if !parsed.facts.isEmpty {
                VStack(spacing: 10) {
                    ForEach(parsed.facts, id: \.label) { fact in
                        HStack(alignment: .top, spacing: 8) {
                            Text(fact.label)
                                .font(.system(size: 14, weight: .bold))
                                .foregroundStyle(Color.yellow)
                                .frame(width: 98, alignment: .leading)

                            Text(fact.value)
                                .font(.system(size: 14, weight: .medium))
                                .foregroundStyle(.white.opacity(0.92))
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }
                    }
                }
                .padding(14)
                .background(
                    RoundedRectangle(cornerRadius: 18)
                        .fill(Color.white.opacity(0.07))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 18)
                        .stroke(Color.white.opacity(0.10), lineWidth: 1)
                )
            }

            if !parsed.description.isEmpty {
                VStack(alignment: .leading, spacing: 10) {
                    Text("About")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundStyle(Color.yellow)

                    Text(parsed.description)
                        .font(.system(size: 15, weight: .medium))
                        .foregroundStyle(.white.opacity(0.92))
                        .multilineTextAlignment(.leading)
                        .lineSpacing(3)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .padding(14)
                .background(
                    RoundedRectangle(cornerRadius: 18)
                        .fill(Color.white.opacity(0.07))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 18)
                        .stroke(Color.white.opacity(0.10), lineWidth: 1)
                )
            }

            if !master.classification.tags.isEmpty {
                FlexibleTagWrap(tags: master.classification.tags)
            }
        }
    }
}

enum CharacterInfoParser {
    struct FactRow {
        let label: String
        let value: String
    }

    static func parse(from raw: String, displayName: String) -> (facts: [FactRow], description: String) {
        let normalized = normalize(raw)
        guard !normalized.isEmpty else { return ([], "") }

        let height = extractHeight(from: normalized)
        let bounty = extractBounty(from: normalized)
        let devilFruit = extractDevilFruit(from: normalized)
        let devilFruitType = extractDevilFruitType(from: normalized)
        let affiliation = extractField(named: "Affiliation", from: normalized)
        let position = extractField(named: "Position", from: normalized)
        let debut = extractField(named: "Debut", from: normalized)

        var facts: [FactRow] = []

        if let debut, !debut.isEmpty {
            facts.append(FactRow(label: "Debut", value: debut))
        }

        if let height, !height.isEmpty {
            facts.append(FactRow(label: "Height", value: height))
        }

        if let affiliation, !affiliation.isEmpty {
            facts.append(FactRow(label: "Affiliation", value: affiliation))
        }

        if let position, !position.isEmpty {
            facts.append(FactRow(label: "Position", value: position))
        }

        var devilFruitParts: [String] = []
        if let devilFruit, !devilFruit.isEmpty {
            devilFruitParts.append(devilFruit)
        }
        if let devilFruitType, !devilFruitType.isEmpty {
            devilFruitParts.append("Type: \(devilFruitType)")
        }
        if !devilFruitParts.isEmpty {
            facts.append(FactRow(label: "Devil Fruit", value: devilFruitParts.joined(separator: " • ")))
        }

        if let bounty, !bounty.isEmpty {
            facts.append(FactRow(label: "Bounty", value: bounty))
        }

        let description = extractDescription(from: normalized, displayName: displayName)

        return (facts, description)
    }

    private static func normalize(_ text: String) -> String {
        text
            .replacingOccurrences(of: "__", with: "")
            .replacingOccurrences(of: "~!", with: "")
            .replacingOccurrences(of: "!~", with: "")
            .replacingOccurrences(of: "[", with: "")
            .replacingOccurrences(of: "]", with: "")
            .replacingOccurrences(of: "\r", with: " ")
            .replacingOccurrences(of: "\n", with: " ")
            .replacingOccurrences(of: "  ", with: " ")
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private static func extractHeight(from text: String) -> String? {
        let pattern = #"Height:\s*([0-9]+\s*cm\s*\([^)]+\))"#
        return firstCapture(pattern: pattern, in: text)
    }

    private static func extractBounty(from text: String) -> String? {
        let pattern = #"Bounty:\s*([0-9][0-9,]*)"#
        return firstCapture(pattern: pattern, in: text)
    }

    private static func extractDevilFruit(from text: String) -> String? {
        guard let range = text.range(of: "Devil Fruit:") else { return nil }
        let tail = String(text[range.upperBound...])

        let stopWords = [
            "Devil Fruit Type:",
            "Bounty:",
            "Debut:",
            "Height:",
            "Affiliation:",
            "Position:",
            "Birthday:",
            "Age:"
        ]

        var endIndex = tail.endIndex
        for word in stopWords {
            if let r = tail.range(of: word), r.lowerBound < endIndex {
                endIndex = r.lowerBound
            }
        }

        let raw = String(tail[..<endIndex]).trimmingCharacters(in: .whitespacesAndNewlines.union(.punctuationCharacters))
        return raw.isEmpty ? nil : raw
    }

    private static func extractDevilFruitType(from text: String) -> String? {
        let pattern = #"Devil Fruit Type:\s*([A-Za-z\- ]+)"#
        return firstCapture(pattern: pattern, in: text)
    }

    private static func extractField(named field: String, from text: String) -> String? {
        guard let range = text.range(of: "\(field):") else { return nil }
        let tail = String(text[range.upperBound...])

        let stopWords = [
            "Debut:",
            "Height:",
            "Affiliation:",
            "Position:",
            "Devil Fruit:",
            "Devil Fruit Type:",
            "Bounty:",
            "Birthday:",
            "Age:"
        ].filter { $0 != "\(field):" }

        var endIndex = tail.endIndex
        for word in stopWords {
            if let r = tail.range(of: word), r.lowerBound < endIndex {
                endIndex = r.lowerBound
            }
        }

        var raw = String(tail[..<endIndex]).trimmingCharacters(in: .whitespacesAndNewlines.union(.punctuationCharacters))

        if field == "Affiliation" || field == "Position" {
            raw = trimTrailingDescription(from: raw, displayName: "")
        }

        return raw.isEmpty ? nil : raw
    }

    private static func extractDescription(from text: String, displayName: String) -> String {
        let normalizedName = displayName.trimmingCharacters(in: .whitespacesAndNewlines)

        let firstSentenceStarters = [
            "\(normalizedName) is ",
            "\(normalizedName) was ",
            "\(normalizedName) (",
            "Red-Haired ",
            "One of ",
            "A former ",
            "A brutal ",
            "He ",
            "She ",
            "They "
        ]

        for starter in firstSentenceStarters {
            if let range = text.range(of: starter) {
                let candidate = String(text[range.lowerBound...])
                let cleaned = cleanDescription(candidate)
                if !cleaned.isEmpty {
                    return cleaned
                }
            }
        }

        return ""
    }

    private static func cleanDescription(_ text: String) -> String {
        text
            .replacingOccurrences(of: "__", with: "")
            .replacingOccurrences(of: "~!", with: "")
            .replacingOccurrences(of: "!~", with: "")
            .replacingOccurrences(of: "[", with: "")
            .replacingOccurrences(of: "]", with: "")
            .replacingOccurrences(of: "  ", with: " ")
            .trimmingCharacters(in: .whitespacesAndNewlines.union(.punctuationCharacters))
    }

    private static func trimTrailingDescription(from text: String, displayName: String) -> String {
        let separators = [
            ". He ",
            ". She ",
            ". They ",
            ". Overall",
            ". However",
            ". Furthermore",
            ". Due to",
            ". According to",
            " is a ",
            " was a "
        ]

        var cutIndex: String.Index?

        for separator in separators {
            if let range = text.range(of: separator), range.lowerBound > text.startIndex {
                if cutIndex == nil || range.lowerBound < cutIndex! {
                    cutIndex = range.lowerBound
                }
            }
        }

        if let cutIndex {
            return String(text[..<cutIndex]).trimmingCharacters(in: .whitespacesAndNewlines.union(.punctuationCharacters))
        }

        return text.trimmingCharacters(in: .whitespacesAndNewlines.union(.punctuationCharacters))
    }

    private static func firstCapture(pattern: String, in text: String) -> String? {
        guard let regex = try? NSRegularExpression(pattern: pattern, options: .caseInsensitive),
              let match = regex.firstMatch(in: text, range: NSRange(text.startIndex..., in: text)),
              let range = Range(match.range(at: 1), in: text) else {
            return nil
        }

        let value = String(text[range]).trimmingCharacters(in: .whitespacesAndNewlines)
        return value.isEmpty ? nil : value
    }
}

struct FlexibleTagWrap: View {
    let tags: [String]

    var body: some View {
        VStack(spacing: 8) {
            ForEach(chunked(tags, size: 3), id: \.self) { row in
                HStack(spacing: 8) {
                    ForEach(row, id: \.self) { tag in
                        Text(tag)
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundStyle(.white)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .background(Color.white.opacity(0.10))
                            .clipShape(Capsule())
                    }
                }
            }
        }
    }

    private func chunked(_ array: [String], size: Int) -> [[String]] {
        stride(from: 0, to: array.count, by: size).map {
            Array(array[$0..<min($0 + size, array.count)])
        }
    }
}
