# OP Games

OP Games is a fan-made collection of *One Piece* minigames for iOS. Build a pirate with the highest bounty you can, assemble a crew to find the One Piece in the fewest days, and compare your best runs with friends.

## How to play

### Bounty Challenge

Build one pirate from ten traits. Each round, choose which character's trait to keep. You might take one character's Haki, another's Devil Fruit, and a third's combat skill. Once you've filled all ten categories, your pirate's total bounty is your score. **Higher is better.**

### Crew Challenge

Recruit one crew member per round. Each pick locks in that role and refreshes the candidates for every open position. If you choose a captain now, the navigator you wanted might be gone next round. Your final lineup determines how long the voyage takes. **Lower is better.**

## Progress and rewards

- Earn one coin for each completed challenge. Spend five coins to unlock a character for your collection.
- Track personal bests and game statistics on your profile.
- Add friends, visit their profiles, and compare scores on the leaderboards.

## Planned games

**Connections**, **Trivia**, and **Bounty Sort** appear on the home screen as previews. They are still in development.

## Run locally

OP Games uses SwiftUI, Firebase Authentication, and Cloud Firestore. You'll need a Mac with Xcode, an iOS 18.4 or later simulator or device, and a Firebase project.

```sh
git clone https://github.com/JoshuaBalbi/OPGames.git
cd OPGames
open "OP Games.xcodeproj"
```

1. Let Xcode resolve the Firebase SDK through Swift Package Manager.
2. [Register the iOS app with Firebase](https://firebase.google.com/docs/ios/setup) using the target's bundle identifier, `com.JoshuaBalbi.OP-Games`. If you change it for signing, use the new identifier in Firebase too.
3. Download `GoogleService-Info.plist` into the `OP Games/` source folder and confirm it belongs to the **OP Games** target. Git ignores this file, so each fresh clone needs a local copy.
4. Enable **Email/Password** in Firebase Authentication. Create a Cloud Firestore database and configure security rules for your development environment.
5. Select the **OP Games** scheme and a simulator or signed device, then press **⌘R**.

Both challenges load their game data from JSON files bundled with the app. Character rewards also require a populated Firestore `characters` collection. For the expected fields and selection logic, see [RewardService.swift](OP%20Games/Services/RewardService.swift).

---

OP Games is an independent fan project unaffiliated with the creators or rights holders of *One Piece*.
