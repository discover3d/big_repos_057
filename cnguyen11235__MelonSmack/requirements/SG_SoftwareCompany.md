# Software Company Simulator Game - Project Requirements Document

## Project Overview
This document outlines the requirements for developing a small 2D simulation game in Godot where the player runs a software company. The game focuses on managing resources to create, market, and sell software products online. It incorporates tycoon-style mechanics with complications such as bugs, employees, market competition, and random events. The game is designed to be simple yet engaging, suitable for a beginner Godot project, with potential for expansion.

### Project Goals
- Create a playable prototype that simulates running a software company.
- Incorporate strategic elements like hiring, software development, marketing, and sales.
- Add realism and challenge through risks (e.g., bugs, competition) and opportunities (e.g., random events).
- Ensure the game is 2D, lightweight, and exportable to platforms like HTML5 for online play.
- Target completion: Basic version in a few hours/days; expandable for more features.

### Scope
- **In Scope**: Core gameplay loop (hire, create, market, sell), UI elements, basic visuals, random events, and win condition.
- **Out of Scope**: Advanced graphics/animations, multiplayer, complex AI, mobile-specific optimizations, or external integrations (e.g., real online sales).

## Functional Requirements

### 1. Game Setup and Environment
- **Engine**: Godot 4.x (free, open-source; download from godotengine.org).
- **Project Type**: 2D project with 2D renderer for performance.
- **Main Scene**: `Main.tscn` with a `Node2D` root node.
- **UI Layer**: `CanvasLayer` for all interactive elements (buttons, labels, etc.).
- **Background**: Simple `Sprite2D` or `ColorRect` (e.g., office-themed image or solid color).
- **Audio/Visual Polish** (Optional): Basic sound effects for actions (using `AudioStreamPlayer`); employee sprites that appear when hired.

### 2. Core Gameplay Mechanics
- **Starting State**: Player begins with $1000 money and 0 employees.
- **Win Condition**: Accumulate $10,000 in money (displayed in UI; trigger a "win" message or scene).
- **Resource Management**:
  - Money: Tracked variable; updated in real-time via `MoneyLabel`.
  - Employees: Hired to improve quality and reduce risks; visual representation optional.
- **Software Development**:
  - Require at least 1 employee to create software.
  - Cost: $100 per creation.
  - Quality: Base random (1-10) + boost from employees (e.g., +2 per employee).
  - Types: Selectable via `OptionButton` (App: balanced, multiplier 1.0; Game: high reward/risk, multiplier 1.5; Tool: stable/low reward, multiplier 0.8).
  - Bugs: Chance (initial 30%, reduced by employees to min 10%) to lower quality by 1-4.
- **Marketing**:
  - Optional action; cost $50.
  - Boosts software quality by 1-3 for better sales.
- **Selling**:
  - Base price: Quality × Type Multiplier × 50.
  - Competition: 20% chance to reduce price by 30%.
  - Updates money and resets software after sale.
- **Random Events** (Triggered on creation):
  - 20% chance: Negative (e.g., lose $300 from server crash).
  - 10% chance: Positive (e.g., gain $200 from investor).
- **Complications**:
  - Bugs and competition add risk.
  - Employees reduce bug chance but cost $200 each.
  - Market competition affects sales unpredictably.

### 3. User Interface
- **Elements**:
  - `MoneyLabel`: Displays "Money: $X | Employees: Y" (updated dynamically).
  - `HireButton`: "Hire Employee ($200)" – Enabled if money >= 200.
  - `SoftwareType`: `OptionButton` with items "App", "Game", "Tool".
  - `CreateButton`: "Create Software ($100)" – Enabled if employees > 0 and money >= 100.
  - `MarketButton`: "Market Software ($50)" – Enabled after creation, if money >= 50.
  - `SellButton`: "Sell Software" – Enabled after creation.
- **Positions** (Example in pixels, relative to top-left):
  - MoneyLabel: (50, 50)
  - HireButton: (50, 100)
  - SoftwareType: (50, 150)
  - CreateButton: (50, 200)
  - MarketButton: (50, 250)
  - SellButton: (50, 300)
- **Feedback**: Update label on events (e.g., append "(Competition hit!)" temporarily).
- **Progress Indicators** (Optional): `ProgressBar` for simulated development time.

### 4. Scripting and Logic
- **Script File**: `main.gd` attached to root `Node2D`.
- **Key Functions**:
  - `_ready()`: Initialize UI, connect signals.
  - `_on_hire_pressed()`: Deduct cost, increment employees, reduce bug chance.
  - `_on_software_type_selected(index)`: Update software_type.
  - `_on_create_pressed()`: Deduct cost, calculate quality (with bugs), increment count, enable market/sell, trigger event.
  - `_on_market_pressed()`: Deduct cost, boost quality.
  - `_on_sell_pressed()`: Calculate price (with competition), add to money, decrement count, disable buttons if count=0.
  - `get_type_multiplier()`: Return multiplier based on type.
  - `_random_event()`: Roll for events and apply effects.
- **Variables**:
  - money, employees, software_count, software_quality, software_type.
  - bug_chance (0.3 initial), market_competition (0.2), costs (employee=200, dev=100, marketing=50).
- **Randomization**: Use `randi_range()`, `randf()` for quality, bugs, events.

### 5. Testing and Debugging
- **Playtesting**: Use F5 to run; verify button states, calculations, and updates.
- **Edge Cases**: Zero money/employees, max quality, repeated actions, event chains.
- **Debug Tools**: Print statements or Godot's debugger for variable tracking.

### 6. Export and Deployment
- **Platforms**: Export via Project > Export (e.g., Windows executable, HTML5 for web).
- **Ideal for Theme**: HTML5 export suits "selling software online" concept.

## Non-Functional Requirements
- **Performance**: Lightweight; target 60 FPS on standard hardware.
- **Usability**: Intuitive UI; no tutorials needed for basic play.
- **Extensibility**: Modular script for adding features (e.g., employee skills, customer feedback, tech upgrades).
- **Documentation**: Refer to Godot docs (docs.godotengine.org) for nodes, GDScript, UI.
- **Assets**: Use free placeholders (e.g., PNG sprites for employees/background); no custom art required initially.

## Risks and Assumptions
- **Risks**: Godot learning curve; balancing mechanics (e.g., too easy/hard).
- **Assumptions**: Developer has basic Godot knowledge; game is single-player; no save system needed for small scope.
- **Dependencies**: Godot engine only; no external libraries.

## Timeline and Milestones
- **Milestone 1 (Setup)**: Install Godot, create project/scene/UI (1-2 hours).
- **Milestone 2 (Core Loop)**: Implement creation/selling with basic script (2-4 hours).
- **Milestone 3 (Complications)**: Add employees, types, bugs, marketing, events (3-5 hours).
- **Milestone 4 (Polish & Test)**: Add visuals, test, export (2-3 hours).
- **Total Estimated Time**: 8-14 hours for prototype.

## Appendices
- **Conversation History Summary** (Basis for Requirements):
  - Initial: Basic 2D game setup in Godot.
  - Clarification: Game about creating/selling software.
  - Enhancement: Add bugs, marketing, random events.
  - Expansion: Company management with employees, software types, competition.
  - Final: Compile into this requirements document for project planning.

This document serves as a complete plan. For implementation, start with Godot setup and iterate based on testing. If expansions are needed, update this file accordingly.