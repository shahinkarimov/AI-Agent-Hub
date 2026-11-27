#!/usr/bin/env python3
"""
AI Agent Hub - Cross-Platform Workstation Auto-Configurator
Sets up MCP configs (Antigravity & Claude Code) on any new machine.
"""

import os
import sys
import json
from pathlib import Path

def configure_mcp():
    home = Path.home()
    
    # 1. Antigravity MCP config
    gemini_config_dir = home / ".gemini" / "config"
    gemini_config_dir.mkdir(parents=True, exist_ok=True)
    mcp_json_path = gemini_config_dir / "mcp_config.json"
    
    mcp_data = {}
    if mcp_json_path.exists():
        try:
            with open(mcp_json_path, "r", encoding="utf-8") as f:
                mcp_data = json.load(f)
        except Exception:
            mcp_data = {}
            
    if "mcpServers" not in mcp_data:
        mcp_data["mcpServers"] = {}
        
    mcp_data["mcpServers"]["memory"] = {
        "command": "npx",
        "args": ["-y", "@modelcontextprotocol/server-memory"]
    }
    mcp_data["mcpServers"]["playwright"] = {
        "command": "npx",
        "args": ["-y", "@playwright/mcp@latest"]
    }
    mcp_data["mcpServers"]["filesystem"] = {
        "command": "npx",
        "args": ["-y", "@modelcontextprotocol/server-filesystem", str(home)]
    }
    
    with open(mcp_json_path, "w", encoding="utf-8") as f:
        json.dump(mcp_data, f, indent=2, ensure_ascii=False)
    print(f"[OK] Antigravity MCP konfiqurasiyası yazıldı: {mcp_json_path}")

    # 2. Claude Code MCP config (~/.claude.json)
    claude_json_path = home / ".claude.json"
    if claude_json_path.exists():
        try:
            with open(claude_json_path, "r", encoding="utf-8") as f:
                c_data = json.load(f)
            if "mcpServers" not in c_data:
                c_data["mcpServers"] = {}
            c_data["mcpServers"]["memory"] = {
                "type": "stdio",
                "command": "npx",
                "args": ["-y", "@modelcontextprotocol/server-memory"]
            }
            c_data["mcpServers"]["playwright"] = {
                "type": "stdio",
                "command": "npx",
                "args": ["-y", "@playwright/mcp@latest"]
            }
            c_data["mcpServers"]["filesystem"] = {
                "type": "stdio",
                "command": "npx",
                "args": ["-y", "@modelcontextprotocol/server-filesystem", str(home)]
            }
            with open(claude_json_path, "w", encoding="utf-8") as f:
                json.dump(c_data, f, indent=2, ensure_ascii=False)
            print(f"[OK] Claude Code MCP konfiqurasiyası yazıldı: {claude_json_path}")
        except Exception as e:
            print(f"[!] Claude Code config yenilənmədi: {e}")

if __name__ == "__main__":
    configure_mcp()
