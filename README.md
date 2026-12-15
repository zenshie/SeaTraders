# Sea Traders

A starter complete-playable 2D side-view trading and naval adventure built with Godot 4.

## Features in this first playable build
- Caribbean port-to-port campaign loop
- Five ports with different commodity prices
- Buy and sell sugar, spices, tobacco, rum, and timber
- Cargo capacity and gold economy
- Real-time, player-paced naval encounters (fire, brace, flee)
- Hull repairs and cargo hold upgrades
- Campaign rewards and milestone bonuses
- Save/load using Godot's `user://` save directory
- Touch-friendly UI buttons and keyboard-independent gameplay

## Run on desktop
1. Install Godot 4.3 or newer from https://godotengine.org/download/
2. Extract this project.
3. In Godot, choose **Import** and select `project.godot`.
4. Press F6/F5 or click **Run Project**.

## Android export
1. Install Android Studio / Android SDK and OpenJDK 17.
2. In Godot, open **Editor > Manage Export Templates** and install matching export templates.
3. Configure Android SDK and Java SDK paths in **Editor Settings > Export > Android**.
4. Add an Android preset under **Project > Export**.
5. Set a unique package identifier (for example `com.yourstudio.seatraders`).
6. Export an APK for testing. For Google Play, export an AAB and complete Play Console setup.

## Controls
All gameplay actions are available through on-screen buttons. The market uses `+` to buy one unit and `−` to sell one unit. Save Game and Load Game are in the left panel.

## Notes
This is an original game prototype inspired by the broad genre of classic sailing-trading adventures. It does not use Tradewinds assets, characters, maps, or code. The current version uses hand-drawn vector-style ship and sea art so it runs without external asset downloads.

## Next development milestones
- Add animated sailing and cannonball projectiles
- Add ship selection, crew, and equipment
- Add contracts, story missions, and rival merchant captains
- Add more ports, dynamic market events, and a campaign ending
- Add sound, music, settings, and polished mobile scaling
