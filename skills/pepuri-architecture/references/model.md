# Architecture model

Start in this skill directory. The SVG path requires only Python 3.9+ and its standard library. Run the following commands with a fresh destination.

```powershell
python scripts/draw.py assets/web-service.json out
# Optional on Windows with PowerShell 7 and desktop Visio
./scripts/New-Topology.ps1 -Spec out/web-service.visio.json -OutDir out
```

## Minimal example

```json
{
  "name": "checkout",
  "title": "Checkout",
  "zones": ["Storefront", "Payments"],
  "nodes": [
    {"id": "shop", "zone": 0, "label": "Store", "kind": "service"},
    {"id": "pay", "zone": 1, "label": "Payment API", "kind": "service"}
  ],
  "links": [
    {"from": "shop", "to": "pay", "label": "Authorize"}
  ]
}
```

- Use a file-safe name, a short title and an optional subtitle. Write labels in the language of the requested output. Use a separate model per language. For Korean Visio filenames pass -Languages ko. The language switch does not translate strings.
- Each zone is a column, indexed from zero. Each row begins at zero. Assign one node per cell. Use unique ASCII IDs beginning with a letter and containing only letters, digits or underscores. Visible labels accept Unicode.
- Kinds include client, service, gateway, database, queue, storage, file, cloud, firewall, compute and component. Use component for other roles. For a Visio override set both stencil (filename stem) and master (NameU) and optionally width in hundredths of an inch. This preserves product colors. SVG still uses the generic kind.
- Each link points from the initiator to the destination. Style defaults to primary. Other values are secondary, planned and muted. Use short labels. Use the planned style together with a label identifying the plan.
- Two links between same-row neighbors get parallel paths. A single link between rows in neighboring columns is diagonal. Same-zone links run along the right side. Links spanning columns route above the top row. Set above to true for a top-row bypass between neighbors. Dense crossings or multiple overlapping detours need manual routing or another view. There is no automatic obstacle detection.
- The optional palette object overrides named six-digit hex values without a hash. Keys include ink, muted, primary, secondary, planned, client, edge and server. The zone backgrounds are defined in ZONES in draw.py.

## Examples

- assets/web-service.json shows separate request and response paths.
- assets/data-pipeline.json shows two ingestion modes and a planned archive.
- assets/hybrid-access.json shows logical sign-in traffic and an in-zone dependency.

## Visio details

The default stencil folder targets the US English installation of Office16 on Windows. Run scripts/List-Masters.ps1 with -Folder and -Pattern to find local masters. Pass -StencilDir to New-Topology.ps1 if needed. Default shapes come from AZUREENTERPRISE_U. The script checks the configured directory and then My Shapes.

For manual adjustment, edit a copy of the generated .visio.json file. Coordinates are hundredths of an inch from the upper left. Node rows contain ID, stencil, master, center X, center Y and width. Link rows contain source, destination, palette key, point weight, line pattern, end arrow, optional bend, ID and optional routing axis. Each glued endpoint uses a node ID, horizontal fraction from left and vertical fraction from bottom. Labels contain center X, center Y, width, text, point size, palette key, bold flag, optional anchor ID and alignment (0 left, 1 center, 2 right). Keep label coordinates aligned with their anchors before rendering.
