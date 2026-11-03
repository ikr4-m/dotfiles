---
name: agent-browser-cdp
description: Connects to the user's active browser via Chrome DevTools Protocol (CDP on port 9222) to inspect accessibility trees, click and fill elements, capture screenshots, view console errors, and debug web applications.
---

# Agent Browser CDP

Control and inspect the user's browser directly via Chrome DevTools Protocol (CDP). Use this for frontend debugging, web app navigation, user flow testing, and visual checks.

## Script Location and Invocation

The bridge script `cdp_agent.py` lives in the same directory as this `SKILL.md` file.

Always call the script using the path to this skill folder (for example `<SKILL_DIR>/cdp_agent.py`):

```bash
# Run with uv (installs playwright automatically if missing)
uv run <SKILL_DIR>/cdp_agent.py <subcommand> [options]

# Or run the script directly if uv is in your PATH
<SKILL_DIR>/cdp_agent.py <subcommand> [options]
```

Note: Replace `<SKILL_DIR>` with the path to this skill folder.

---

## Browser Setup

Start your browser (Google Chrome, Brave, Chromium, or Edge) with remote debugging enabled:

```bash
google-chrome --remote-debugging-port=9222
# or
brave --remote-debugging-port=9222
```

By default, the script connects to `http://localhost:9222`. To use a different address, pass `--cdp-url <url>` or set the `CDP_URL` environment variable.

---

## Recommended Workflow for Agents

1. **Check connection and open tabs:**
   Run `status` to list open tabs and make sure the browser is connected.
2. **Take a page snapshot:**
   Run `snapshot` to read the Accessibility Tree (AXTree). This gives a clean list of UI elements and selector hints without wasting tokens on raw HTML.
3. **Interact with elements (if needed):**
   Use selectors from the snapshot to `click` or `type`.
4. **Inspect console errors:**
   Run `console` to check for runtime errors or uncaught exceptions.
5. **Take visual checks:**
   Run `screenshot` to verify layout or visual UI changes.

---

## CLI Commands

### 1. `status`
Check CDP connection and list all open tabs.
```bash
uv run <SKILL_DIR>/cdp_agent.py status
```

### 2. `snapshot`
Read the active page as a compact Accessibility Tree. Each interactive element includes a ready-to-use Playwright selector hint.
```bash
# Formatted text tree (token efficient)
uv run <SKILL_DIR>/cdp_agent.py snapshot

# Target a specific tab by index or URL
uv run <SKILL_DIR>/cdp_agent.py --tab-index 1 snapshot
uv run <SKILL_DIR>/cdp_agent.py --tab-url "localhost:3000" snapshot

# Raw JSON output
uv run <SKILL_DIR>/cdp_agent.py snapshot --json
```

### 3. `click`
Click an element using a Playwright selector or text match.
```bash
uv run <SKILL_DIR>/cdp_agent.py click 'role=button[name="Submit"]'
uv run <SKILL_DIR>/cdp_agent.py click 'text=Sign In'
uv run <SKILL_DIR>/cdp_agent.py click '#login-btn'
```

### 4. `type`
Type text into an input field.
```bash
# Type text directly
uv run <SKILL_DIR>/cdp_agent.py type 'role=textbox[name="Email"]' "user@example.com"

# Clear existing input first and press Enter after typing
uv run <SKILL_DIR>/cdp_agent.py type 'role=textbox[name="Search"]' "keyword" --clear --press-enter
```

### 5. `press`
Press a keyboard key on the page.
```bash
uv run <SKILL_DIR>/cdp_agent.py press Enter
uv run <SKILL_DIR>/cdp_agent.py press Escape
```

### 6. `navigate`
Navigate the active tab to a new URL or open the URL in a new tab.
```bash
uv run <SKILL_DIR>/cdp_agent.py navigate "http://localhost:3000/dashboard"
uv run <SKILL_DIR>/cdp_agent.py navigate "http://localhost:3000" --new-tab
```

### 7. `screenshot`
Capture a screenshot of the active tab and save it to a local PNG file.
```bash
# Save to an automatic temporary file
uv run <SKILL_DIR>/cdp_agent.py screenshot

# Specify output path and capture the full page
uv run <SKILL_DIR>/cdp_agent.py screenshot --path /tmp/app_preview.png --full-page
```

### 8. `console`
Capture JavaScript console logs, runtime errors, and uncaught exceptions.
```bash
uv run <SKILL_DIR>/cdp_agent.py console
uv run <SKILL_DIR>/cdp_agent.py console --wait-ms 1000
```

### 9. `network`
View recent network requests loaded by the page.
```bash
uv run <SKILL_DIR>/cdp_agent.py network
```

### 10. `eval`
Run JavaScript directly in the page context and return the result.
```bash
uv run <SKILL_DIR>/cdp_agent.py eval "window.location.href"
uv run <SKILL_DIR>/cdp_agent.py eval "document.title"
```

### 11. `reload`
Reload the active page to trigger a fresh build or reload data.
```bash
uv run <SKILL_DIR>/cdp_agent.py reload
```
