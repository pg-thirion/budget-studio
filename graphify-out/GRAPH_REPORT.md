# Graph Report - budget-studio  (2026-11-29)

## Corpus Check
- 41 files · ~27,729 words
- Verdict: corpus is large enough that graph structure adds value.
- Unclassified: 38 file(s) not represented in the graph (top: .xml 11, (none) 7, .plist 4)
- WARNING: 38 of 140 files seen (27%) have no supported extractor and are missing from this graph entirely. It may look complete while representing only part of the codebase.

## Summary
- 484 nodes · 545 edges · 32 communities (18 shown, 14 thin omitted)
- Extraction: 100% EXTRACTED · 0% INFERRED · 0% AMBIGUOUS
- Token cost: 0 input · 0 output

## Community Hubs (Navigation)
- workspace.dart
- budget_home.dart
- main.dart
- reports.dart
- editors.dart
- cloud.dart
- sign_in.dart
- pubspec.yaml
- AppDelegate
- package.json
- package:material_ui/material_ui.dart
- Ledger / Budget Studio
- vercel.json
- analysis_options.yaml
- Changelog
- FlutterActivity
- LaunchImage.imageset/README.md
- StatelessWidget
- CustomPainter
- theme.dart
- _CloudBudgetState
- BudgetHome
- build_pack.py
- Ledger Google Play publishing pack
- _reports

## God Nodes (most connected - your core abstractions)
1. `dependencies` - 8 edges
2. `Ledger / Budget Studio` - 7 edges
3. `build()` - 6 edges
4. `Ledger Google Play publishing pack` - 6 edges
5. `AppDelegate` - 5 edges
6. `Ledger for Android and iOS` - 5 edges
7. `Workspace` - 4 edges
8. `_CloudBudgetState` - 4 edges
9. `scripts` - 4 edges
10. `BudgetHome` - 3 edges

## Surprising Connections (you probably didn't know these)
- `BudgetHome` --inherits--> `StatefulWidget`  [EXTRACTED]
  mobile/lib/budget_home.dart → None  _Bridges community 26 → community 25_
- `SignInScreen` --inherits--> `StatefulWidget`  [EXTRACTED]
  mobile/lib/sign_in.dart → None  _Bridges community 25 → community 6_

## Import Cycles
- None detected.

## Communities (32 total, 14 thin omitted)

### Community 0 - "workspace.dart"
Cohesion: 0.04
Nodes (51): actual, actualBalance, actualFor, actualIncome, actualOutgoings, bytes, cents, classificationOf (+43 more)

### Community 1 - "budget_home.dart"
Cohesion: 0.04
Nodes (44): _annual, appearance, _budget, _budgetGroup, build, _category, _categoryIcons, _changed (+36 more)

### Community 2 - "main.dart"
Cohesion: 0.04
Nodes (37): _appearance, _auth, build, client, _cloud, _cloudUrl, _conflict, createState (+29 more)

### Community 3 - "reports.dart"
Cohesion: 0.04
Nodes (50): action, allocationScale, amount, annualCards, budgetColor, budgetRemaining, build, children (+42 more)

### Community 4 - "editors.dart"
Cohesion: 0.06
Nodes (33): amount, available, classification, currentItem, date, desc, editCategory, editGoal (+25 more)

### Community 5 - "cloud.dart"
Cohesion: 0.18
Nodes (6): client, CloudWorkspace, left, _sameJson, save, WorkspaceConflict

### Community 6 - "sign_in.dart"
Cohesion: 0.10
Nodes (17): build, _busy, client, _confirm, createState, dispose, _email, _formKey (+9 more)

### Community 7 - "pubspec.yaml"
Cohesion: 0.09
Nodes (21): dependencies, file_selector, flutter, intl, material_ui, share_plus, shared_preferences, supabase_flutter (+13 more)

### Community 8 - "AppDelegate"
Cohesion: 0.12
Nodes (6): Flutter, AppDelegate, SceneDelegate, RunnerTests, Testing, UIKit

### Community 9 - "package.json"
Cohesion: 0.13
Nodes (16): dependencies, @supabase/supabase-js@^2.49.4, devDependencies, vite@^7.0.0, engines, node, name, private (+8 more)

### Community 10 - "package:material_ui/material_ui.dart"
Cohesion: 0.10
Nodes (12): main, main, main, main, sampleMonth, main, main, demoWorkspace (+4 more)

### Community 11 - "Ledger / Budget Studio"
Cohesion: 0.14
Nodes (12): Android APK, Backups and sync, iOS, Ledger for Android and iOS, Run and test, Configure Supabase, Deploy to Vercel, Ledger / Budget Studio (+4 more)

### Community 13 - "vercel.json"
Cohesion: 0.40
Nodes (4): buildCommand, framework, headers, outputDirectory

### Community 14 - "analysis_options.yaml"
Cohesion: 0.50
Nodes (3): analyzer, exclude, include

### Community 19 - "StatelessWidget"
Cohesion: 0.15
Nodes (12): body, build, _PolicySection, PrivacyPolicyScreen, title, AmountRow, AnnualCashFlow, _ChartLegend (+4 more)

### Community 24 - "theme.dart"
Cohesion: 0.11
Nodes (15): amoled, AppAppearance, background, black, border, buttonPadding, buttonSize, dark (+7 more)

### Community 25 - "_CloudBudgetState"
Cohesion: 0.33
Nodes (4): _CloudBudget, _CloudBudgetState, LedgerApp, _LedgerAppState

### Community 29 - "Ledger Google Play publishing pack"
Cohesion: 0.29
Nodes (6): Complete the remaining Console declarations, Ledger Google Play publishing pack, Privacy page and GitHub Pages, Rebuild the assets, Release binary: not included, Upload these files

## Knowledge Gaps
- **262 isolated node(s):** `_Page`, `workspace`, `status`, `onSignOut`, `onTheme` (+257 more)
  These have ≤1 connection - possible missing edges or undocumented components. (Counts symbols only; 376 node(s) total have ≤1 connection when file, concept and rationale nodes are included.)
- **14 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `Workspace` connect `main.dart` to `workspace.dart`, `budget_home.dart`, `reports.dart`?**
  _High betweenness centrality (0.053) - this node is a cross-community bridge._
- **What connects `_Page`, `workspace`, `status` to the rest of the system?**
  _262 weakly-connected nodes found - possible documentation gaps or missing edges._
- **Should `workspace.dart` be split into smaller, more focused modules?**
  _Cohesion score 0.03508771929824561 - nodes in this community are weakly interconnected._
- **Why does `AppAppearance` connect `theme.dart` to `budget_home.dart`, `main.dart`?**
  _High betweenness centrality (0.011) - this node is a cross-community bridge._
- **Should `budget_home.dart` be split into smaller, more focused modules?**
  _Cohesion score 0.037037037037037035 - nodes in this community are weakly interconnected._
- **Why does `Json` connect `workspace.dart` to `reports.dart`?**
  _High betweenness centrality (0.006) - this node is a cross-community bridge._
- **Should `main.dart` be split into smaller, more focused modules?**
  _Cohesion score 0.0392156862745098 - nodes in this community are weakly interconnected._