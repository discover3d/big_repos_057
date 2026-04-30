# Melon Smack: Futuristic RTS Game Project Requirements and Plan

## 1. Project Overview
### 1.1 Project Title
Melon Smack - An Inspirational Futuristic 2D Real-Time Strategy (RTS) Game.

### 1.2 Project Description
This game is a tycoon-style RTS simulation inspired by Elon Musk's ventures, focusing on wealth accumulation, technological advancement, and planetary colonization. Players start on Earth, found companies (e.g., PayPal, Tesla, SpaceX), unlock a tech tree, automate processes with robots, and expand to planets like the Moon and Mars. The core loop involves quests, resource management, robot tasks, and repeating tech upgrades across planets. The game emphasizes innovation, perseverance, and multi-planetary expansion with motivational themes.

- **Genre**: 2D top-down RTS/Tycoon with RPG elements.
- **Engine**: Godot 4.5.
- **Platform**: Desktop (PC/Mac/Linux), Mobile (iOS, Android).
- **Win Condition**: Establish a sustainable multi-planetary empire (e.g., fully colonize Mars).
- **Theme**: Sci-fi, futuristic, inspirational (e.g., quotes like "The future is multi-planetary!").
- **Art Style**: Pixel art with sci-fi tilesets (16x16 or 32x32 pixels) for maps, robots, and tech elements.

### 1.3 High-Level Goals
- Implement a tech tree with stats boosts and R&D points.
- Manage resources, robots, maps/sub-maps, inventory, and data saving/loading.
- Ensure autonomous robot behaviors and planetary expansion.
- Provide UI for upgrades, maps, and inventory.
- Plan for testing: Start with Earth map, basic techs, one robot, and expand iteratively.

## 2. Game Concept and Mechanics
### 2.1 Core Gameplay Loop
1. **Wealth Accumulation (Earth Start)**: Found companies to generate passive income and unlock tech.
2. **Tech Unlocking**: Use resources and R&D points to progress through tiers, gaining stats boosts.
3. **Automation and Expansion**: Deploy robots for mining/tasks; unlock new maps/planets.
4. **Quests and Progression**: Complete big quests (e.g., Plan to Mars) and sub-quests to advance.
5. **Repeat on Planets**: Apply tech tree routines to upgrade each planet (e.g., build life support on Mars).

### 2.2 Key Features
- **Tech Tree**: 5 tiers with prerequisites, costs (Materials/Energy), unlocks, and stats boosts (e.g., +10% material rate). Integrated with R&D points for cost reductions.
- **Resources**: Materials and Energy, generated passively and via mining. Per-map/sub-map tracking.
- **Robots**: Autonomous units (e.g., Mining Drones, Humanoid Robots) that perform tasks (mine, build, move). Stored in inventory; deployed on maps.
- **Maps and Sub-Maps**: Main planets (Earth, Moon, Mars) unlocked via tech; sub-maps (e.g., caves) accessed via portals with local resources.
- **Inventory**: Stores robot counts and items (e.g., Battery, Circuit); required for some tech unlocks.
- **R&D Points**: Generated passively by building technical companies; used to reduce tech costs (up to 50% reduction).
- **Quests**: Structured as big quests (e.g., Accumulate Wealth) with sub-quests (e.g., Unlock Optimus).
- **UI**: Toggleable screens for upgrades (tech tree), maps (selection/teleport), inventory (item counts).
- **Saving/Loading**: Full game state persistence (resources, techs, robots, maps, inventory, R&D).

### 2.3 Inspirational Elements
- Motivational quotes and pop-ups on milestones.
- Tech inspired by real ventures: Neuralink (telepathy), SpaceX (rockets), Tesla (cars), etc.
- Futuristic expansions: Quantum Computing, Nanobots, Singularity AI.

## 3. Technical Requirements
### 3.1 Engine and Setup
- **Godot Version**: 4.5 (2D project named "MelonSmack").
- **Project Structure**:
  - `Main.tscn`: Root scene with Camera2D, UI CanvasLayer.
  - `Autoloads`: ResourceManager, TechTree, RobotManager, MapManager, InventoryManager, DataManager, R&DManager.
  - `Scenes`: Units (Robot.tscn), Maps (Earth.tscn, etc.), SubMaps (SubCave.tscn), UI (UpgradeScreen.tscn, MapUI.tscn, InventoryUI.tscn).
- **Input Map**: Hotkeys for UI (U: Upgrade, M: Map, I: Inventory, S: Save, L: Load); arrow keys for camera pan, mouse wheel for zoom.
- **Tilesets**: Sci-fi pixel art from sources like OpenGameArt (e.g., "Sci-Fi Tileset") for maps, rockets, robots.

### 3.2 System Components
#### 3.2.1 Tech Tree (TechTree.gd)
- Dictionary-based structure with tiers, costs, prereqs, unlocks, boosts.
- Boosts apply to units/buildings (e.g., unit_speed * 1.1).
- Integrated with R&D for cost reduction; checks inventory for item requirements.

#### 3.2.2 Resource Management (ResourceManager.gd)
- Tracks Materials/Energy with passive generation (timer-based).
- Affordability checks; spends for tech unlocks.

#### 3.2.3 Robot Management (RobotManager.gd)
- Spawns robots from inventory; assigns tasks per map.
- Manages mining targets; integrates with boosts and sub-maps.

#### 3.2.4 Robot Unit (Robot.tscn / Robot.gd)
- Autonomous tasks via enum (IDLE, MINE, BUILD, MOVE).
- Physics-based movement; timers for mining; applies boosts (e.g., add_health).

#### 3.2.5 Map Management (MapManager.gd)
- Dictionary of maps with unlock status, scenes, sub-maps.
- Loads/teleports between main/sub-maps; unlocks via tech (e.g., Rocket unlocks Moon).
- Portal Area2D for sub-map entry.

#### 3.2.6 Inventory Management (InventoryManager.gd)
- Categories for robots/items; add/remove methods.
- Checks/spends items for tech unlocks; deploys robots.

#### 3.2.7 Data Management (DataManager.gd)
- Centralizes saving/loading (JSON): resources, techs, robots, maps, inventory, R&D.
- Per-sub-map resource tracking; hotkeys for save/load.

#### 3.2.8 R&D Points (R&DManager.gd)
- Passive generation based on technical companies (e.g., +5/sec per company).
- Spends to reduce tech costs; displayed in UI.

#### 3.2.9 UI Components
- **UpgradeScreen**: Lists tech buttons with costs/boosts; resources/R&D display.
- **MapUI**: Map selection buttons; save/load buttons.
- **InventoryUI**: Item/robot count labels.

### 3.3 Sub-Map Specifics
- Sub-maps as child scenes in main maps.
- Local ResourceNodes for isolated mining/resources.
- Transitions via portals; resources updated in DataManager.

## 4. Development Plan
### 4.1 Phases
1. **Setup (Week 1)**: Create project, autoloads, main scene, basic TileMap (Earth).
2. **Core Systems (Weeks 2-3)**: Implement TechTree, ResourceManager, R&DManager; test unlocks/boosts.
3. **Robots and Tasks (Week 4)**: Build Robot.tscn; integrate RobotManager and autonomous behaviors.
4. **Maps and Navigation (Week 5)**: Add maps/sub-maps, MapManager, portals; test teleporting.
5. **Inventory and Data (Week 6)**: Implement InventoryManager, DataManager; add save/load.
6. **UI and Polish (Week 7)**: Create/toggle UI screens; add sounds, particles, quotes.
7. **Testing and Iteration (Week 8)**: Test full loop (Earth to Mars); balance costs/boosts; fix bugs.

### 4.2 Risks and Mitigations
- **Complexity**: Modular autoloads reduce coupling; test incrementally.
- **Performance**: Optimize robot pathfinding (add NavigationAgent2D if needed).
- **Assets**: Use free sci-fi tilesets; placeholder sprites initially.
- **Scope Creep**: Stick to merged features; add expansions post-MVP.

### 4.3 Tools and Resources
- **Godot 4.x**: Download from godotengine.org.
- **Assets**: OpenGameArt, itch.io (e.g., sci-fi tiles, space backgrounds).
- **Testing**: Playtest mode; focus on core loop first.

This document merges all discussions into a complete plan. Next steps: Implement Phase 1 and prototype Earth map with basic tech/robot.

