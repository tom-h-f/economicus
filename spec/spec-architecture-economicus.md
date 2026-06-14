---
title: Economicus - Architecture and Game Design Specification
version: 0.1
date_created: 2026-06-14
last_updated: 2026-06-14
owner: Tom French
tags: [architecture, design, game, simulation, economics]
---

# Introduction

Economicus is a zoomed-out, isometric 2D macro-economic simulation game built in Godot 4.6
(.NET). The player acts as a state policy-maker steering a semi-autonomous economy driven by
population needs, emergent private firms, regional markets, and a physical logistics network.
The design is inspired by Victoria 3 but focuses more narrowly on economics, supply chains, and
data visualisation. This document defines the requirements, constraints, and interfaces for the
simulation core, the presentation layer, and their integration.

## 1. Purpose & Scope

Purpose: provide an unambiguous, machine-readable reference for building Economicus incrementally,
starting from a minimal vertical slice and scaling to the full design without architectural
rewrites.

Scope: covers the simulation domain model, the tick loop, the Godot scene/UI layer, the C#/GDScript
split, the charting integration (tau-plot), and the phased delivery plan. Excludes art direction,
audio, narrative, and multiplayer (none planned).

Audience: the developer (Tom) and AI agents implementing or modifying the codebase.

Assumptions:
- Godot 4.6.3 mono and .NET 10 SDK are installed.
- The tau-plot addon (v0.1.2) is present and enabled.
- Single-player, local, real-time simulation.

## 2. Definitions

- **Pop**: a population group within a region with a size, wealth/money, and a basket of needs.
- **Need**: a quantity of a good a pop wants to consume per tick (e.g. food).
- **Good**: a tradable commodity (raw, intermediate, or finished).
- **Recipe**: an input-goods -> output-goods transformation performed by a production building.
- **Building**: an entity occupying one or more tiles that produces, transforms, or services goods.
- **Region**: a contiguous group of tiles with its own local market, pops, and stockpiles.
- **Market**: the per-region price-discovery mechanism that clears supply and demand per good.
- **Tile**: a single isometric grid cell; one of terrain, building (or part of one), or road/rail.
- **Logistics network**: the graph of road/rail tiles over which goods flow between regions.
- **Investment pool**: accumulated private capital that auto-funds profitable buildings.
- **Construction queue**: state-directed building projects funded by the government.
- **Tick**: one discrete advance of the simulation; its in-game time meaning is a tunable constant.
- **Sim core**: the engine-agnostic C# simulation logic, free of Godot node dependencies.
- **Glue**: GDScript that wires sim data to Godot scenes, UI, and charts.

## 3. Requirements, Constraints & Guidelines

### Domain & gameplay
- **REQ-001**: Player role is state / policy-maker; the player never hand-places individual private firms.
- **REQ-002**: Demand emerges from pops with wealth and per-good need baskets, not from fixed curves.
- **REQ-003**: Each region maintains its own market and clears prices locally per good per tick.
- **REQ-004**: Goods flow between regions over the physical road/rail tile network as abstract flow
  with capacity and distance cost; price gaps drive flow direction.
- **REQ-005**: Buildings are created by two channels: a private investment pool reacting to profit,
  and a state construction queue.
- **REQ-006**: A tile may be terrain, a building (spanning one or more tiles), or road/rail.
- **REQ-007**: Regions are contiguous tile groups.

### Simulation
- **REQ-010**: The simulation advances in fixed discrete ticks with pause and speed controls.
- **REQ-011**: The in-game time meaning of one tick is a single tunable constant set during balancing.
- **REQ-012**: Each tick resolves, in order: production, consumption/demand, price update, history recording.
- **REQ-013**: The sim records per-good history (at least price and stockpile) for charting.

### Architecture
- **CON-001**: The sim core is written in C# and MUST NOT reference Godot node types; it is unit-testable in isolation.
- **CON-002**: UI and scene wiring (glue) is written in GDScript.
- **CON-003**: A single C# `Node` (the sim host) owns the sim core, drives ticks, and exposes data and a
  tick signal to GDScript. It is the only sanctioned C#<->GDScript boundary for sim data.
- **CON-004**: Charts use the tau-plot addon; time-series use SCATTER overlays with a continuous x axis.
- **CON-006**: The world is rendered in 3D using the Kenney low-poly building meshes (.glb) viewed
  through an orthographic Camera3D at an isometric angle (not 2D TileMapLayer). The iso "tile" grid
  is a logical 3D grid; cell size matches the ~1x1 unit mesh footprint.
- **CON-007**: No ground/floor is rendered. Buildings float on the grid; the rendered world grows
  outward (spiral layout from origin) as the economy adds buildings. Rendering reads sim building
  data only; it never feeds back into the sim (keeps CON-001 intact).
- **CON-005**: Only the `scale` parameter (region count, pop count, good count, map size) changes when
  scaling from the vertical slice; structure stays fixed.
- **GUD-001**: Keep the sim core deterministic given a seed to aid testing and reproducibility.
- **GUD-002**: Prefer data-driven definitions (goods, recipes, needs) over hard-coded logic so content scales.
- **GUD-003**: Numeric balance values are placeholders until measured; do not treat them as final.
- **PAT-001**: Sim core exposes plain data; glue pulls typed arrays (PackedFloat64Array) each tick to rebuild charts.

## 4. Interfaces & Data Contracts

Sim host node (C#, attached to a scene node) exposes to GDScript:
- Signal `tick_advanced` emitted after each tick resolves.
- `Tick` (int): current tick index.
- `PriceSeries(good)` -> PackedFloat64Array: price history for a good.
- `StockSeries(good)` -> PackedFloat64Array: stockpile history for a good.
- `TickAxis()` -> PackedFloat64Array: x values (tick indices) aligned with the series.
- `SetSpeed(ticksPerSecond)` / `Pause()` / `Resume()`.

Sim core data model (C#, no Godot deps):
- `Good` (enum/registry), `Recipe` (inputs, outputs), `Pop` (size, money, needs),
  `Building` (recipe, level), `Region` (pops, buildings, stockpiles, market, history),
  `Market` (price per good, clearing), `Simulation` (Tick(), regions, rng seed).

## 5. Acceptance Criteria

- **AC-001**: Given the vertical slice, when the sim runs, then food price changes over ticks in response
  to supply/demand imbalance and is charted live via tau-plot.
- **AC-002**: Given the project on a fresh import, when Godot loads it, then no parse or script errors occur.
- **AC-003**: Given the sim core, when run headless without Godot scenes, then it ticks and produces history
  arrays (enables unit testing per CON-001).

## 6. Test Automation Strategy

- Sim core: C# unit tests (xUnit/NUnit) run via `dotnet test`, no Godot dependency (CON-001, AC-003).
- Integration: headless Godot run of the main scene for N ticks asserting no errors (AC-002).
- Validate the vertical slice end-to-end before scaling (CON-005).

## 7. Rationale & Context

- State policy-maker role + emergent firms keeps the game zoomed-out and economics-centric, unlike
  factory-placement games (REQ-001, REQ-005).
- Regional markets + physical logistics make transport the core spatial puzzle (REQ-003, REQ-004).
- C# sim core / GDScript glue leverages .NET typing and testability where logic is dense, and GDScript
  ergonomics where it touches nodes (CON-001..003).

## 8. Dependencies & External Integrations

- **PLT-001**: Godot Engine 4.6.3 (mono).
- **PLT-002**: .NET 10 SDK; project targets the Godot.NET.Sdk 4.6.3.
- **EXT-001**: tau-plot addon v0.1.2 for charting (BSD-3).

## 9. Phased Delivery Plan

- **Phase 0 (vertical slice)**: one region; pops with one food need; a two-step chain
  (farm -> grain, mill -> food); market clears price each tick; live SCATTER chart of price over ticks.
  No logistics, no construction UI. Proves sim + glue + chart loop.
- **Phase 1**: multiple goods and recipes; pop wealth and multi-good need baskets; investment pool.
- **Phase 2 (in progress)**: 3D world render - ortho iso Camera3D + Kenney .glb building meshes,
  floating on an expanding spiral grid driven by sim buildings (done: see CON-006/007). Next:
  terrain/ground, building footprints spanning multiple cells, regions as tile groups, click-select.
- **Phase 3**: road/rail network, multi-region trade, price arbitrage over logistics.
- **Phase 4**: state policy (taxes, tariffs, subsidies, laws), construction queue, dashboards.

## 10. Open / Deferred Decisions

- Exact tick-to-game-time mapping (deferred to balancing, REQ-011).
- Price-clearing algorithm specifics (band-nudge vs excess-demand solver) - start simple, revisit.
- Save/load format.
- Discrete vehicles vs abstract flow for late-game logistics (abstract chosen for now, pluggable).
