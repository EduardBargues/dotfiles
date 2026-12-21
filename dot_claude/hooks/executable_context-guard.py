#!/usr/bin/env python3 -I
"""SessionStart guard: warn when anything new starts loading into every session.
Silent when nothing changed. Accept current state: context-guard.py --accept"""
import json, os, sys
H = os.path.expanduser("~")
BASE = os.path.join(H, ".claude/hooks/context-guard.baseline.json")

def load(p, default):
    try:
        with open(p) as f: return json.load(f)
    except Exception: return default

def snapshot():
    cfg = load(os.path.join(H, ".claude.json"), {})
    st = load(os.path.join(H, ".claude/settings.json"), {})
    plugins = load(os.path.join(H, ".claude/plugins/installed_plugins.json"), {}).get("plugins", {})
    sk = os.path.join(H, ".claude/skills")
    return {
        "user_mcp_servers": sorted(cfg.get("mcpServers", {})),
        "plugins": sorted(plugins),
        "enabled_plugins": sorted(k for k, v in st.get("enabledPlugins", {}).items() if v),
        "user_skills": sorted(d for d in os.listdir(sk) if not d.startswith(".")) if os.path.isdir(sk) else [],
        "claudeai_connectors_disabled": st.get("env", {}).get("ENABLE_CLAUDEAI_MCP_SERVERS") == "false",
    }

cur = snapshot()
if "--accept" in sys.argv or not os.path.exists(BASE):
    with open(BASE, "w") as f: json.dump(cur, f, indent=2)
    print("context-guard: baseline saved", file=sys.stderr); sys.exit(0)

base = load(BASE, {})
msgs = []
for k, v in cur.items():
    if isinstance(v, list):
        added = sorted(set(v) - set(base.get(k, [])))
        if added: msgs.append(f"new {k}: {', '.join(added)}")
    elif v != base.get(k):
        msgs.append(f"{k} changed to {v}")
if msgs:
    print("CONTEXT GUARD: global context grew since baseline -> " + "; ".join(msgs)
          + ". Tell the user once. If intended, they run: ~/.claude/hooks/context-guard.py --accept")
