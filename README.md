# Pepuri Visio

Draw editable infrastructure diagrams with Microsoft Visio and export matching PNGs for technical articles and presentations. This repository contains a Codex skill, two PowerShell scripts and an English Exchange Server lab example.

![Exchange Server SE CU1 diagram showing OWA access, inbound and outbound SMTP, and DNS resolution](examples/Exchange-SE-CU1-en.png)

The example follows HTTPS on TCP 443 and SMTP on TCP 25 across the network edge. The dashed violet line shows a planned outbound route. The diagram documents the design. Verify the live route separately.

## Requirements

- Windows with PowerShell 7 and a licensed desktop installation of Microsoft Visio.
- The sample uses the installed AZUREENTERPRISE_U, AZURECLOUD_U and MICROSOFTPRODUCTS_U stencils. Check your Visio edition and language folder if any are missing.

## Install the Codex skill

Clone this repository and copy the skill into your personal skills directory. Run these commands in PowerShell.

```powershell
git clone https://github.com/Pepuri/drawingArchitecture.git
Set-Location drawingArchitecture
$skills = Join-Path $HOME '.codex/skills'
New-Item -ItemType Directory -Force -Path $skills | Out-Null
$target = Join-Path $skills 'pepuri-visio'
if (Test-Path $target) { throw 'Review your existing pepuri-visio installation before replacing it.' }
Copy-Item -Recurse ./skills/pepuri-visio -Destination $target
```

Start a new Codex session and try this prompt.

> Use $pepuri-visio to draw the Exchange lab from the sample. Show how a remote user reaches OWA, how mail reaches the mailbox server, and how an internal client resolves the mail hostname. Export an editable Visio file and an English PNG.

## Run the example directly

From the repository root, use PowerShell 7 to run the renderer.

```powershell
$skill = './skills/pepuri-visio'
& "$skill/scripts/New-Topology.ps1" -OutDir ./out
```

Open **out/Exchange-SE-CU1-en.vsdx** in Visio to move devices or edit labels. Use **out/Exchange-SE-CU1-en.png** for a blog or a slide. The renderer reopens the drawing and checks connector endpoints before exporting. Choose a fresh output directory for each revision.

## Adapt the diagram

Copy the example before editing. Start with the hostnames and labels, then adjust the positions and connections.

```powershell
Copy-Item "$skill/assets/exchange.json" ./my-lab.json
# Edit my-lab.json and save it as UTF-8.
& "$skill/scripts/New-Topology.ps1" -Spec ./my-lab.json -OutDir ./my-lab
```

See the [skill guide](skills/pepuri-visio/SKILL.md) for the coordinate system, connector syntax, color palette and review checklist.

### Find installed shapes

```powershell
& "$skill/scripts/List-Masters.ps1" -Pattern 'Router|Firewall|Exchange|Domain Controller'
```

If Visio stores stencils elsewhere, pass the actual directory to List-Masters.ps1 with `-Folder` and to New-Topology.ps1 with `-StencilDir`. The renderer checks that directory first, then Visio's My Shapes folders.

## License

The repository code and documentation are available under the [MIT License](LICENSE). Microsoft product icons and stencil artwork remain subject to their respective terms. The repository does not distribute Microsoft stencil libraries.
