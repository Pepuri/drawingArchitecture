# Pepuri Architecture

Create consistent architecture diagrams for technical blogs, presentations and design reviews. Start with the system you want to explain. Define its boundaries, components and flows, then render a portable SVG or an editable Microsoft Visio drawing.

![A web application showing a request and its response across four network boundaries](examples/web-service-en.png)

[Skill instructions](skills/pepuri-architecture/SKILL.md) · [Model guide](skills/pepuri-architecture/references/model.md) · [Portable SVG](examples/web-service.svg)

## Install the Codex skill

Copy the [pepuri-architecture folder](skills/pepuri-architecture) into your personal Codex skills directory. The following PowerShell commands keep an existing installation intact.

```powershell
git clone https://github.com/Pepuri/drawingArchitecture.git
Set-Location drawingArchitecture
$skills = Join-Path $HOME '.codex/skills'
New-Item -ItemType Directory -Force -Path $skills | Out-Null
$target = Join-Path $skills 'pepuri-architecture'
if (Test-Path $target) { throw 'Review your existing installation before replacing it.' }
Copy-Item -Recurse ./skills/pepuri-architecture -Destination $target
```

Start a new Codex session. Describe the architecture in your own language. For example:

> Use $pepuri-architecture to diagram a checkout service. Show the browser, gateway, orders API and payment processor. Separate the provider boundary, distinguish the response path, and leave unknown ports unlabeled. Export an SVG for a blog.

> Use $pepuri-architecture to show streaming and nightly batch ingestion on one slide. Mark the proposed archive path with a dashed arrow. Create an editable Visio drawing and a PNG.

## Run without Codex

Python 3.9 or newer is sufficient for SVG output. From the repository root run:

```sh
python skills/pepuri-architecture/scripts/draw.py skills/pepuri-architecture/assets/web-service.json out
```

Open **out/web-service.svg** in a browser. Copy and adapt the [model](skills/pepuri-architecture/assets/web-service.json) to create your own diagram. Use a fresh output folder each time.

For **VSDX and PNG**, use PowerShell 7 on Windows with desktop Visio installed, after running the Python command above.

```powershell
./skills/pepuri-architecture/scripts/New-Topology.ps1 -Spec ./out/web-service.visio.json -OutDir ./out
```

The Visio renderer uses installed masters and verifies connection targets after reopening the drawing. The SVG uses portable vector symbols. Both follow the same layout and color conventions. The sample Visio drawings require the AZUREENTERPRISE_U stencil. See the model guide for custom masters and folder settings.

## More examples

### Streaming and batch data

![Separate real-time and batch paths with a planned archive](examples/data-pipeline-en.png)

[Model](skills/pepuri-architecture/assets/data-pipeline.json) · [SVG](examples/data-pipeline.svg)

### Hybrid access

![Logical user access through a firewall and a cloud identity dependency](examples/hybrid-access-en.png)

[Model](skills/pepuri-architecture/assets/hybrid-access.json) · [SVG](examples/hybrid-access.svg)

The grid handles small to medium diagrams. For a complex mesh, split the system into views or adjust the generated Visio layout manually. Inspect each export for overlaps and validate the actual routing before publishing.

### Earlier Exchange example

The [original pepuri-visio skill](skills/pepuri-visio) and [Exchange lab preview](examples/Exchange-SE-CU1-en.png) remain available for existing workflows. New diagrams can start with any domain.

## License

Code and documentation are available under the [MIT License](LICENSE). Microsoft product icons and stencil artwork remain subject to their respective terms. This repository does not distribute Microsoft stencil libraries.
