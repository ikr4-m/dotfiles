#!/usr/bin/env -S uv run --script
# /// script
# requires-python = ">=3.10"
# dependencies = [
#     "playwright>=1.40.0",
# ]
# ///
import argparse
import json
import os
import sys
import time
from typing import Any, Dict, List, Optional

CDP_DEFAULT_URL = os.environ.get("CDP_URL", "http://localhost:9222")


def format_axtree(node: Dict[str, Any], depth: int = 0) -> List[str]:
    lines = []
    role = node.get("role", "")
    name = node.get("name", "").strip()
    value = node.get("value", "")
    description = node.get("description", "").strip()
    keyshortcuts = node.get("keyshortcuts", "")
    
    # State flags
    flags = []
    if node.get("disabled"):
        flags.append("disabled")
    if node.get("focused"):
        flags.append("focused")
    if node.get("selected"):
        flags.append("selected")
    if node.get("checked") is not None:
        flags.append(f"checked={node.get('checked')}")
    if node.get("expanded") is not None:
        flags.append(f"expanded={node.get('expanded')}")
    if node.get("level"):
        flags.append(f"level={node.get('level')}")
        
    flag_str = f" [{', '.join(flags)}]" if flags else ""
    val_str = f' value="{value}"' if value else ""
    desc_str = f' desc="{description}"' if description else ""
    shortcut_str = f' key="{keyshortcuts}"' if keyshortcuts else ""
    
    # Determine selector hint for interactive elements
    selector_hint = ""
    if role in ["button", "link", "checkbox", "radio", "tab", "menuitem", "switch"]:
        if name:
            selector_hint = f' (selector: role={role}[name="{name}"])'
    elif role in ["textbox", "searchbox", "combobox", "spinbutton"]:
        if name:
            selector_hint = f' (selector: role={role}[name="{name}"])'

    label_parts = []
    if name:
        label_parts.append(f'"{name}"')
    if val_str:
        label_parts.append(val_str.strip())
    if desc_str:
        label_parts.append(desc_str.strip())
    if shortcut_str:
        label_parts.append(shortcut_str.strip())

    content_str = " " + " ".join(label_parts) if label_parts else ""

    # Filter out empty generic containers without semantics
    is_structural = role in ["none", "generic", "group"] and not content_str and not flag_str
    
    if not is_structural:
        indent = "  " * depth
        lines.append(f"{indent}- <{role}>{content_str}{flag_str}{selector_hint}")
        next_depth = depth + 1
    else:
        next_depth = depth

    for child in node.get("children", []):
        lines.extend(format_axtree(child, next_depth))

    return lines


def get_browser_and_page(p, cdp_url: str, tab_index: Optional[int] = None, tab_url: Optional[str] = None, tab_title: Optional[str] = None):
    try:
        browser = p.chromium.connect_over_cdp(cdp_url)
    except Exception as err:
        sys.stderr.write(
            f"Error: Gagal tersambung ke browser CDP di {cdp_url}.\n"
            "Pastikan browser sudah berjalan dengan port remote debugging aktif.\n"
            "Contoh menjalankan browser:\n"
            "  google-chrome --remote-debugging-port=9222\n"
            "  brave --remote-debugging-port=9222\n"
            "  chromium --remote-debugging-port=9222\n\n"
            f"Detail error: {err}\n"
        )
        sys.exit(1)

    if not browser.contexts:
        sys.stderr.write("Error: Tidak ada browser context yang aktif di CDP.\n")
        sys.exit(1)

    context = browser.contexts[0]
    pages = context.pages

    if not pages:
        # Buat tab baru jika tidak ada tab terbuka
        page = context.new_page()
        return browser, page

    if tab_index is not None:
        if 0 <= tab_index < len(pages):
            return browser, pages[tab_index]
        sys.stderr.write(f"Error: Tab index {tab_index} tidak ditemukan (tersedia 0-{len(pages)-1}).\n")
        sys.exit(1)

    if tab_url:
        for p_cand in pages:
            if tab_url.lower() in p_cand.url.lower():
                return browser, p_cand

    if tab_title:
        for p_cand in pages:
            if tab_title.lower() in p_cand.title().lower():
                return browser, p_cand

    # Default ke tab aktif terakhir
    return browser, pages[-1]


def cmd_status(p, args):
    browser, _ = get_browser_and_page(p, args.cdp_url)
    context = browser.contexts[0]
    pages = context.pages
    output = {
        "cdp_url": args.cdp_url,
        "total_tabs": len(pages),
        "tabs": []
    }
    for idx, pg in enumerate(pages):
        output["tabs"].append({
            "index": idx,
            "title": pg.title(),
            "url": pg.url,
            "is_default_target": (idx == len(pages) - 1)
        })
    print(json.dumps(output, indent=2, ensure_ascii=False))


def cmd_snapshot(p, args):
    browser, page = get_browser_and_page(p, args.cdp_url, args.tab_index, args.tab_url, args.tab_title)
    meta = {
        "title": page.title(),
        "url": page.url
    }
    print(f"URL: {meta['url']}")
    print(f"Title: {meta['title']}")
    print("--- Accessibility Tree (AXTree) ---")
    
    if args.json:
        cdp = page.context.new_cdp_session(page)
        cdp.send("Accessibility.enable")
        ax_data = cdp.send("Accessibility.getFullAXTree")
        print(json.dumps(ax_data, indent=2, ensure_ascii=False))
    else:
        try:
            aria_tree = page.locator(":root").aria_snapshot()
            if aria_tree and aria_tree.strip():
                print(aria_tree.strip())
            else:
                print("(Halaman kosong atau tidak memiliki accessibility tree)")
        except Exception:
            cdp = page.context.new_cdp_session(page)
            cdp.send("Accessibility.enable")
            ax_data = cdp.send("Accessibility.getFullAXTree")
            print(json.dumps(ax_data, indent=2, ensure_ascii=False))


def cmd_navigate(p, args):
    browser, page = get_browser_and_page(p, args.cdp_url, args.tab_index, args.tab_url, args.tab_title)
    if args.new_tab:
        page = browser.contexts[0].new_page()
    page.goto(args.url, wait_until="domcontentloaded", timeout=15000)
    print(json.dumps({
        "status": "success",
        "url": page.url,
        "title": page.title()
    }, indent=2, ensure_ascii=False))


def cmd_click(p, args):
    browser, page = get_browser_and_page(p, args.cdp_url, args.tab_index, args.tab_url, args.tab_title)
    page.click(args.selector, timeout=args.timeout)
    print(json.dumps({
        "status": "success",
        "action": "click",
        "selector": args.selector,
        "current_url": page.url
    }, indent=2, ensure_ascii=False))


def cmd_type(p, args):
    browser, page = get_browser_and_page(p, args.cdp_url, args.tab_index, args.tab_url, args.tab_title)
    if args.clear:
        page.fill(args.selector, "", timeout=args.timeout)
    page.fill(args.selector, args.text, timeout=args.timeout)
    if args.press_enter:
        page.press(args.selector, "Enter")
    print(json.dumps({
        "status": "success",
        "action": "type",
        "selector": args.selector,
        "text_length": len(args.text)
    }, indent=2, ensure_ascii=False))


def cmd_press(p, args):
    browser, page = get_browser_and_page(p, args.cdp_url, args.tab_index, args.tab_url, args.tab_title)
    page.keyboard.press(args.key)
    print(json.dumps({
        "status": "success",
        "action": "press",
        "key": args.key
    }, indent=2, ensure_ascii=False))


def cmd_screenshot(p, args):
    browser, page = get_browser_and_page(p, args.cdp_url, args.tab_index, args.tab_url, args.tab_title)
    path = args.path
    if not path:
        timestamp = int(time.time())
        path = f"/tmp/browser_screenshot_{timestamp}.png"
    
    page.screenshot(path=path, full_page=args.full_page)
    print(json.dumps({
        "status": "success",
        "action": "screenshot",
        "file_path": os.path.abspath(path),
        "url": page.url
    }, indent=2, ensure_ascii=False))


def cmd_console(p, args):
    browser, page = get_browser_and_page(p, args.cdp_url, args.tab_index, args.tab_url, args.tab_title)
    cdp = page.context.new_cdp_session(page)
    logs = []

    def on_log_entry(event):
        entry = event.get("entry", {})
        level = entry.get("level", "info").upper()
        text = entry.get("text", "")
        url = entry.get("url", "")
        line = entry.get("lineNumber", "")
        loc = f" ({url}:{line})" if url else ""
        logs.append(f"[{level}] {text}{loc}")

    def on_console_api(event):
        msg_type = event.get("type", "log").upper()
        args_list = event.get("args", [])
        values = []
        for arg in args_list:
            if "value" in arg:
                values.append(str(arg["value"]))
            elif "description" in arg:
                values.append(str(arg["description"]))
            else:
                values.append(json.dumps(arg))
        msg = " ".join(values)
        logs.append(f"[{msg_type}] {msg}")

    def on_exception(event):
        details = event.get("exceptionDetails", {})
        text = details.get("text", "")
        exception = details.get("exception", {}).get("description", "")
        logs.append(f"[EXCEPTION] {text}: {exception}".strip(": "))

    cdp.on("Log.entryAdded", on_log_entry)
    cdp.on("Runtime.consoleAPICalled", on_console_api)
    cdp.on("Runtime.exceptionThrown", on_exception)

    cdp.send("Log.enable")
    cdp.send("Runtime.enable")
    
    page.wait_for_timeout(args.wait_ms)
    
    print(f"URL: {page.url}")
    print(f"Total log entries captured: {len(logs)}")
    if logs:
        print("\n".join(logs))
    else:
        print("(Tidak ada error atau log baru)")


def cmd_network(p, args):
    browser, page = get_browser_and_page(p, args.cdp_url, args.tab_index, args.tab_url, args.tab_title)
    js_code = """
    (() => {
        const list = window.performance.getEntriesByType('resource');
        return list.slice(-30).map(r => ({
            name: r.name,
            type: r.initiatorType,
            duration_ms: Math.round(r.duration),
            size_bytes: r.transferSize
        }));
    })()
    """
    entries = page.evaluate(js_code)
    print(json.dumps({
        "url": page.url,
        "recent_resources": entries
    }, indent=2, ensure_ascii=False))


def cmd_eval(p, args):
    browser, page = get_browser_and_page(p, args.cdp_url, args.tab_index, args.tab_url, args.tab_title)
    result = page.evaluate(args.script)
    if isinstance(result, (dict, list)):
        print(json.dumps(result, indent=2, ensure_ascii=False))
    else:
        print(result)


def cmd_reload(p, args):
    browser, page = get_browser_and_page(p, args.cdp_url, args.tab_index, args.tab_url, args.tab_title)
    page.reload(wait_until="domcontentloaded", timeout=15000)
    print(json.dumps({
        "status": "success",
        "action": "reload",
        "url": page.url,
        "title": page.title()
    }, indent=2, ensure_ascii=False))


def main():
    parser = argparse.ArgumentParser(description="CDP Agent Bridge for AI Harness")
    parser.add_argument("--cdp-url", default=CDP_DEFAULT_URL, help="Chrome DevTools Protocol URL (default: http://localhost:9222)")
    parser.add_argument("--tab-index", type=int, default=None, help="Target tab index (0-based)")
    parser.add_argument("--tab-url", default=None, help="Target tab by partial URL match")
    parser.add_argument("--tab-title", default=None, help="Target tab by partial title match")

    subparsers = parser.add_subparsers(dest="command", required=True)

    # status
    subparsers.add_parser("status", help="Check CDP connection and list open tabs")

    # snapshot
    p_snap = subparsers.add_parser("snapshot", help="Extract accessibility tree and interactive elements")
    p_snap.add_argument("--json", action="store_true", help="Output raw JSON instead of formatted tree")

    # navigate
    p_nav = subparsers.add_parser("navigate", help="Navigate to a URL")
    p_nav.add_argument("url", help="Target URL")
    p_nav.add_argument("--new-tab", action="store_true", help="Open in a new tab")

    # click
    p_click = subparsers.add_parser("click", help="Click an element by selector")
    p_click.add_argument("selector", help="Playwright selector (e.g. 'role=button[name=\"Submit\"]', 'text=Login', '#btn')")
    p_click.add_argument("--timeout", type=int, default=5000, help="Timeout in ms (default: 5000)")

    # type
    p_type = subparsers.add_parser("type", help="Fill text into an input field")
    p_type.add_argument("selector", help="Input selector")
    p_type.add_argument("text", help="Text to fill")
    p_type.add_argument("--clear", action="store_true", help="Clear input before typing")
    p_type.add_argument("--press-enter", action="store_true", help="Press Enter after typing")
    p_type.add_argument("--timeout", type=int, default=5000, help="Timeout in ms (default: 5000)")

    # press
    p_press = subparsers.add_parser("press", help="Press keyboard key")
    p_press.add_argument("key", help="Key name (e.g. Enter, Escape, Tab, ArrowDown)")

    # screenshot
    p_ss = subparsers.add_parser("screenshot", help="Capture screenshot of active page")
    p_ss.add_argument("--path", default=None, help="Output image path (default: /tmp/browser_screenshot_<time>.png)")
    p_ss.add_argument("--full-page", action="store_true", help="Capture full scrollable page")

    # console
    p_con = subparsers.add_parser("console", help="Dump console errors and runtime logs")
    p_con.add_argument("--wait-ms", type=int, default=500, help="Wait duration in ms to collect buffered logs (default: 500)")

    # network
    subparsers.add_parser("network", help="Inspect recent resource requests")

    # eval
    p_eval = subparsers.add_parser("eval", help="Evaluate JavaScript expression in page context")
    p_eval.add_argument("script", help="JavaScript code snippet")

    # reload
    subparsers.add_parser("reload", help="Reload the target tab")

    args = parser.parse_args()

    # Lazy import Playwright only inside main execution
    from playwright.sync_api import sync_playwright

    with sync_playwright() as p:
        cmd_map = {
            "status": cmd_status,
            "snapshot": cmd_snapshot,
            "navigate": cmd_navigate,
            "click": cmd_click,
            "type": cmd_type,
            "press": cmd_press,
            "screenshot": cmd_screenshot,
            "console": cmd_console,
            "network": cmd_network,
            "eval": cmd_eval,
            "reload": cmd_reload,
        }
        handler = cmd_map.get(args.command)
        if handler:
            handler(p, args)


if __name__ == "__main__":
    main()
