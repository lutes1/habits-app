---
name: basic-workflow
description: Always apply this workflow for every task in this repository; always run the app on the iOS simulator using the Xcode MCP (iPhone 17).
---

# Basic Workflow

Use this workflow for every task in this repo.

## Required step

At the start of each task, ensure the app is running in the iOS simulator via the Xcode MCP on iPhone 17:
- Discover workspace/project if not set, then set session defaults.
- Boot/open the iPhone 17 simulator if needed.
- Run the app with `build_run_sim` (prefer Xcodebuild if incremental fails).
If the app is already running, relaunch it so it is freshly running for the task.
