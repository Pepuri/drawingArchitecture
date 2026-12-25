---
name: pepuri-visio
description: Create editable Microsoft Visio infrastructure diagrams and matching PNGs for Exchange, Windows Server, Active Directory, Hyper-V, and network labs. Use for architecture drawings, traffic paths, and Visio stencil selection. Requires Windows and desktop Visio for rendering.
---

# Pepuri Visio

## Plan the drawing

1. Identify the audience, network boundaries, devices, services, and verified traffic directions. Distinguish planned routes from tested ones. Confirm routing separately from source NAT.
2. Copy assets/exchange.json to the project and replace the example data. Keep prior drawings intact. Use a single instance of each device unless the topology requires more.
3. Prefer installed Microsoft Visio stencils and official Microsoft Learn architecture icons. Use a generic device for an on-premises role where appropriate. Use custom artwork only when needed. Do not redistribute vendor stencil libraries.
4. Place internet traffic above internal client and DNS paths. Group related devices by network boundary. Keep protocol names, ports and arrowheads visible at article width. Leave long explanations in the accompanying article.

## Style

Use the sample palette and lightly tinted network regions. Keep server symbols charcoal, clients slate, routers navy and firewalls dark slate. Preserve product colors for Exchange and DNS. Use blue for HTTPS, teal for inbound SMTP and dashed violet for planned outbound SMTP. Label proposed routes directly. Respect user-specified colors and conventions.

## JSON reference

Coordinates use 100 units per inch from the upper left. Use the sample file as a working reference.

- `name` sets the output stem. Use letters, digits, underscores and hyphens. `w` and `h` set the page size.
- `nodes` entries use `[id, stencil stem, master NameU, centerX, centerY, width]`. Preserve the master aspect ratio. Find names with scripts/List-Masters.ps1.
- `lines` entries use `[from, to, color, weightPt, linePattern, endArrow, bendY, id]`. The last two fields are optional. Use null for bendY on a named straight line. Use bendY for a vertical-horizontal-vertical connection between top and bottom ports.
- Glue endpoints with `[nodeId, xFractionFromLeft, yFractionFromBottom]`. For example, `["Edge",1,0.5]` is the middle of the right edge. An absolute `[x,y]` endpoint is unglued. Keep node and line IDs unique ignoring case.
- `labels` entries use `[centerX, centerY, width, text, sizePt, color, bold, anchorId, alignment]`. Use 1 for bold or 0 for regular. Optional anchor IDs make labels follow devices or lines. Alignment is 0 for left, 1 for center and 2 for right.
- English is the default. For bilingual output provide each translated label as a pair in Korean, English order and pass `-Languages ko,en` when invoking the script from PowerShell. Single strings are reused unchanged.
- `bands` entries use `[left, top, right, bottom, red, green, blue]` in drawing order.
- `palette` maps color names to six hexadecimal digits without a hash sign. `deviceColors` maps node IDs to palette names. Only recolor monochrome masters because the fill applies recursively.

## Render and review

Run from the skill directory in PowerShell 7 with project paths supplied by the caller.

```powershell
./scripts/New-Topology.ps1 -Spec $projectSpec -OutDir $newOutputFolder
```

Review the input for credentials, public addresses, private identifiers and unintended hostnames. The IPv4 check catches many public literals but does not cover IPv6 or metadata. Inspect the exported file properties before sharing.

Check that the reported connections match the expected count. Inspect each PNG at full size and at 850 pixels wide. Check clipping, line crossings, port labels, arrow directions and alignment. Move a device in a disposable copy to verify anchored text and connectors. Deliver the VSDX and PNG, preserving earlier versions. Publish only when requested.
