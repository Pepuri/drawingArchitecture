---
name: pepuri-architecture
description: Design and review architecture diagrams for software, infrastructure, cloud, security, identity, integration, and data systems. Use for architecture drawings, network topologies, deployment views, service or data flows, and diagrams for blogs and slides. Produce portable SVG or editable Microsoft Visio and PNG using the Pepuri visual style.
---

# Pepuri Architecture

## Choose the view

Start with the question the reader must answer. Reuse the visual language across domains. Derive the topology from the request, supplied documents and verified project facts. Never import example hosts, products, ports or protocols by default.

- **System context** shows who uses the system and where ownership changes.
- **Deployment** groups workloads by site, environment, cluster, tenant or failure domain. Keep logical components distinct from their physical hosts.
- **Request or identity flow** follows the actual initiator and response, including authentication, authorization and trust boundaries. Distinguish logical redirects from physical network routes.
- **Data flow** follows producers, transformations, queues, stores and consumers. Include direction, cadence and delivery mode when known.
- **Resilience** shows active and standby paths, replication direction and the failover trigger. Do not infer redundancy from a repeated icon.

Choose the smallest useful view. For dense designs, separate the overview from detailed flows. If a fact is missing, omit it or mark it as proposed. Ask only when the answer would change the topology materially.

## Apply the visual language

Use a white page, dark navy text, thin accents and lightly tinted regions. Use charcoal for infrastructure, slate for clients, and deep navy for gateways. Keep original colors for vendor products. Prefer official vendor artwork and installed Microsoft Visio or Microsoft Learn shapes where appropriate. Preserve aspect ratios and avoid redistributing vendor libraries. Use generic symbols when the product is unknown.

Name each region for its purpose. Arrange the main flow left to right where practical. Align comparable nodes and keep one instance per component unless replicas or contexts matter. Put each label beside its path. Use blue for the main flow, teal for a second flow, muted gray for dependencies and violet dashes for planned paths. Explain direction and status with labels as well as color. Avoid decorative cards, redundant footers, empty headings and long explanatory text inside the diagram.

## Produce the deliverable

Follow the requested tool, audience and language. Use these principles for native slide or diagram shapes when the user wants an editable slide. For blog images, keep text legible at 850 px. For slides, fit the target frame and shorten labels before shrinking text.

For a new drawing, create a project JSON model using [the model guide](references/model.md). Use the examples in assets only as patterns. Run scripts/draw.py with Python 3.9+ for a standalone SVG and a Visio layout. For desktop Visio use scripts/New-Topology.ps1 to render the layout to editable VSDX and PNG. Keep the project model with the deliverables. Use fresh output folders. The SVG uses original generic symbols and the Visio renderer uses installed masters.

For richer layouts or an existing diagram, preserve its native format where possible. The automatic grid is optional. Use manual placement when a grid would imply a false boundary or obscure important connections. If an editable format cannot be produced, state which output is available.

## Review

- Trace each path in both the source and the export. Check endpoints, arrow direction, boundaries and unverified claims.
- Inspect for overlaps, detached labels, line crossings, uneven spacing and missing glyphs. Review a reduced copy at the intended display width. Revise and render again when needed.
- For Visio, verify reported endpoints after reopen. Move a device in a disposable copy to check labels and connectors.
- Review text, URLs, file properties, metadata, public addresses, credentials and personal information before sharing. The IP checks are partial. Use documentation addresses for public examples. Publish only on request.
