---
title: Architecture
status: draft
last_reviewed: {{today}}
review_after_days: 90
owner: {{owner}}
sources: [{{sources}}]
---

# Architecture

## System context

```mermaid
flowchart LR
  {{context_edges: `user([<stated users>]) --> system[<project name>]` only when vision states the users, else `system[<project name>]`; then one line per external system from the code map draft, `system --> ext[(Name)]`, `-.->` for an INFERRED one; no line without one}}
```

{{context: users as stated, and the external systems the code map draft names, each with its tag and path}}

Source: {{source: `<path>:<line>` or `interview, <date>`; drop this line when the section reads Not yet documented. or every statement carries a tag with a path}}

## Containers

| Container | Technology | Responsibility | Evidence |
|---|---|---|---|
| {{container}} | {{technology}} | {{responsibility: as stated, else Not yet documented.}} | {{path: EXTRACTED or INFERRED with a path}} |

## Building blocks

```mermaid
flowchart LR
  {{module_edges: one line per dependency edge of the code map draft, `a --> b` for EXTRACTED, `a -.-> b` (dashed) for INFERRED}}
```

| From | To | Tag | Evidence |
|---|---|---|---|
| {{from}} | {{to}} | {{tag: EXTRACTED or INFERRED, from the code map draft}} | {{edge_path}} |

{{modules: main modules and entry points from the code map draft, each with its tag and path; responsibilities and boundaries only as stated}}

Source: {{source: `<path>:<line>` or `interview, <date>`; drop this line when the section reads Not yet documented. or every statement carries a tag with a path}}

## Runtime view

{{runtime: one or two important flows, step by step, read from code with tags and paths or stated}}

Source: {{source: `<path>:<line>` or `interview, <date>`; drop this line when the section reads Not yet documented. or every statement carries a tag with a path}}

## Deployment

{{deployment: where and how it runs, read from configuration with tags and paths or stated}}

Source: {{source: `<path>:<line>` or `interview, <date>`; drop this line when the section reads Not yet documented. or every statement carries a tag with a path}}

## Decisions

Architecture decisions are recorded in [adr/](adr/README.md).
