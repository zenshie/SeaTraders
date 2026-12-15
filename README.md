# 🌊 Sea Traders

<p align="center">
  <strong>A 2D Trading & Naval Adventure</strong>
</p>

<p align="center">
  Trade between Caribbean ports, manage your cargo, upgrade your ship, and survive naval encounters.
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Godot-4.3%2B-478CBF?style=for-the-badge&logo=godotengine&logoColor=white" />
  <img src="https://img.shields.io/badge/Language-GDScript-478CBF?style=for-the-badge" />
  <img src="https://img.shields.io/badge/Status-Playable%20%7C%20In%20Development-orange?style=for-the-badge" />
</p>

---

## 🎮 About the Game

**Sea Traders** is a 2D side-view trading and naval adventure built with Godot 4.

Set across a Caribbean port-to-port campaign, the game lets players buy and sell commodities, manage cargo and gold, travel between ports, encounter enemy vessels, and improve their ships.

The current build is playable and features a functioning trading economy, naval encounters, campaign progression, and save/load functionality.

The project is actively being developed, with additional gameplay features and visual improvements planned.

## ✨ Features

### ⚓ Trading & Economy
- Caribbean port-to-port campaign.
- Five ports with different commodity prices.
- Buy and sell sugar, spices, tobacco, rum, and timber.
- Cargo capacity and gold management.
- Campaign rewards and milestone bonuses.
- Delivery opportunities between ports.

### 🚢 Naval Gameplay
- Real-time, player-paced naval encounters.
- Fire, brace, and flee combat options.
- Hull damage and repairs.
- Cargo hold upgrades.
- Enemy vessels and naval encounters.

### 🗺️ Exploration & Progression
- Caribbean trade route map.
- Port selection and estimated travel distances.
- Dynamic sea conditions affecting arrival times.
- Captain's log and voyage updates.
- Reputation and captain ranks.
- Crew recruitment and roster access.

### 💾 Game Systems
- Save and load functionality.
- Godot `user://` save directory.
- Touch-friendly UI buttons.
- Keyboard-independent gameplay.

---

## 📸 Gameplay Screenshots

Screenshots from the current playable build.

### 🗺️ Harbor of Havana

Explore the Caribbean map, select destinations, manage commodities, and access port activities.

![Harbor of Havana](screenshots/harbor.png)

### ⚔️ Naval Engagement

Encounter enemy ships and choose how to respond during naval encounters.

![Naval Engagement](screenshots/naval-engagement.png)

### ⛵ Automatic Voyage

Travel between ports while monitoring sea conditions, cargo, and voyage progress.

![Automatic Voyage](screenshots/auto-voyage.png)

---

## 🛠️ Built With

- **Game Engine:** Godot Engine 4.3+
- **Programming Language:** GDScript
- **Visuals:** Hand-drawn vector-style ship and sea art
- **Save System:** Godot `user://` directory

---

## 🚀 Getting Started

### Run on Desktop

1. Install Godot 4.3 or newer from [godotengine.org](https://godotengine.org/download/).
2. Clone or download this repository.
3. Extract the project if downloaded as a ZIP.
4. Open Godot and choose **Import**.
5. Select the project's `project.godot` file.
6. Press F6/F5 or click **Run Project**.

### Android Export

1. Install Android Studio, Android SDK, and OpenJDK 17.
2. In Godot, open **Editor > Manage Export Templates** and install matching export templates.
3. Configure Android SDK and Java SDK paths in **Editor Settings > Export > Android**.
4. Add an Android preset under **Project > Export**.
5. Set a unique package identifier, for example `com.yourstudio.seatraders`.
6. Export an APK for testing. For Google Play, export an AAB and complete Play Console setup.

---

## 🎮 Controls

All gameplay actions are available through on-screen buttons.

- **Market:** Use `+` to buy one unit and `−` to sell one unit.
- **Save Game:** Available in the left panel.
- **Load Game:** Available in the left panel.

---

## 🗺️ Development Roadmap

### Completed
- [x] Initial playable build.
- [x] Five-port trading campaign.
- [x] Commodity trading and economy.
- [x] Naval encounter system.
- [x] Hull repairs and cargo upgrades.
- [x] Save/load functionality.
- [x] Dynamic sea conditions.

### Planned
- [ ] Animated sailing and cannonball projectiles.
- [ ] Ship selection, crew, and equipment.
- [ ] Contracts and story missions.
- [ ] Rival merchant captains.
- [ ] More ports and dynamic market events.
- [ ] Campaign ending.
- [ ] Sound, music, and settings.
- [ ] Further visual polish and mobile scaling.

---

## 📝 Development Notes

Sea Traders is an original game prototype inspired by the broad genre of classic sailing-trading adventures.

It does not use Tradewinds assets, characters, maps, or code.

The current version uses hand-drawn vector-style ship and sea art so it runs without external asset downloads.

---

## 👨‍💻 Developer

**Shiezen Kris Tabanao**

Software Developer | Backend Developer | Indie Game Developer

---

<p align="center">
  <i>Sea Traders — Trade, Sail, Survive.</i>
</p>
