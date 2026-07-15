---
name: graph-explore
description: code-review-graph MCPツールの使い分けリファレンス。グラフが構築済みのプロジェクトでコード探索・影響分析・コードレビューを行う時、どのグラフツール（semantic_search_nodes / query_graph / detect_changes / get_impact_radius 等）を使うべきか確認する時に読む。
---

# code-review-graph MCP Tools

**IMPORTANT: When the knowledge graph covers the project's main
language, use the code-review-graph MCP tools BEFORE Grep/Glob/Read
to explore the codebase.** The graph is faster, cheaper (fewer tokens),
and gives you structural context (callers, dependents, test coverage)
that file scanning cannot.
If unsure, check coverage with `list_graph_stats_tool` first. For repos
the graph barely covers (markdown-heavy wikis, unsupported languages),
go straight to Grep/Glob/Read.

## When to use graph tools FIRST

- **Exploring code**: `semantic_search_nodes` or `query_graph` instead of Grep
- **Understanding impact**: `get_impact_radius` instead of manually tracing imports
- **Code review**: `detect_changes` + `get_review_context` instead of reading entire files
- **Finding relationships**: `query_graph` with callers_of/callees_of/imports_of/tests_for
- **Architecture questions**: `get_architecture_overview` + `list_communities`

Fall back to Grep/Glob/Read **only** when the graph doesn't cover what you need.

## Key Tools

| Tool | Use when |
|------|----------|
| `detect_changes` | Reviewing code changes — gives risk-scored analysis |
| `get_review_context` | Need source snippets for review — token-efficient |
| `get_impact_radius` | Understanding blast radius of a change |
| `get_affected_flows` | Finding which execution paths are impacted |
| `query_graph` | Tracing callers, callees, imports, tests, dependencies |
| `semantic_search_nodes` | Finding functions/classes by name or keyword |
| `get_architecture_overview` | Understanding high-level codebase structure |
| `refactor_tool` | Planning renames, finding dead code |

## Workflow

1. The graph auto-updates on file changes (via hooks).
2. Use `detect_changes` for code review.
3. Use `get_affected_flows` to understand impact.
4. Use `query_graph` pattern="tests_for" to check coverage.
