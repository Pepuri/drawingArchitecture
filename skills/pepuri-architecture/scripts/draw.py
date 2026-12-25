"""Compile a small architecture model into portable SVG and a Visio layout."""
import argparse
import math
import json
import re
from collections import Counter
from html import escape
from pathlib import Path
from unicodedata import east_asian_width

COLORS = dict(ink="152442", muted="465675", primary="075FC5", secondary="006E65",
              planned="8A399D", client="64748B", server="374151", edge="1E3A5F")
ZONES = [("F1F5FA","7186A4"), ("F3F1FF","8260DA"), ("F1F8FF","2181EE"),
         ("ECF8F6","159A8F"), ("F7F4FC","8871B5")]
# Visio master, width, color and portable SVG geometry on an 80-unit canvas.
ICONS = {
 "client": ("Laptop Computer",112,"client","M10 14H70V58H10Z M2 65H78"),
 "gateway": ("Gateway",100,"edge","M6 40H74 M16 30L6 40L16 50 M64 30L74 40L64 50 M40 7V73 M30 17L40 7L50 17 M30 63L40 73L50 63"),
 "service": ("Application Server",76,"server","M7 11H73V69H7Z M7 26H73 M17 18H19 M31 38L21 47L31 56 M49 38L59 47L49 56"),
 "database": ("Database Server",70,"server","M10 17C10 1 70 1 70 17S10 33 10 17V63C10 79 70 79 70 63V17 M10 40C10 56 70 56 70 40"),
 "compute": ("Server (Generic)",48,"server","M16 5H64V75H16Z M26 18H54 M26 29H54 M26 62H29"),
 "queue": ("Queue, General",108,"edge","M4 15H76 M4 65H76 M8 27H22V53H8Z M33 27H47V53H33Z M58 27H72V53H58Z"),
 "storage": ("Storage",90,"server","M6 25L17 9H63L74 25V68H6Z M6 25H74 M19 48H33 M56 48H59"),
 "file": ("File, General",72,"client","M14 5H48L66 23V75H14Z M48 5V23H66 M26 38H54 M26 51H54"),
 "cloud": ("Cloud",110,"edge","M19 62C-1 62 0 31 18 31C23 4 60 7 60 33C81 31 82 62 62 62Z"),
 "firewall": ("Firewall",104,"edge","M5 10H75V70H5Z M5 30H75 M5 50H75 M40 10V30 M22 30V50 M58 30V50 M40 50V70"),
 "component": ("Application (Blank For Text)",86,"server","M10 16H70V64H10Z M22 31H58 M22 48H45")
}


def require(ok, message):
    if not ok:
        raise ValueError(message)


def build(d):
    colors = {**COLORS, **d.get("palette", {})}
    require(all(re.fullmatch("[0-9a-fA-F]{6}", v) for v in colors.values()), "Use six-digit hex colors")
    zones, nodes, links = d["zones"], d["nodes"], d["links"]
    require(zones and nodes, "Provide zones and nodes")
    require(re.fullmatch("[a-zA-Z0-9_-]+", d["name"]), "Invalid output name")
    columns = {n["id"]:n["zone"] for n in nodes}
    def overpass(e):
        return e.get("above",False) or abs(columns[e["from"]]-columns[e["to"]])>1
    for e in links:
        require(e["from"] in columns and e["to"] in columns,"Unknown endpoint")
    lanes = sum(overpass(e) for e in links)
    occupied, places = set(), {}
    for n in nodes:
        key, z, row = n["id"], n["zone"], n.get("row", 0)
        require(re.fullmatch("[A-Za-z][A-Za-z0-9_]*", key) and key.lower() not in occupied, f"Invalid or duplicate ID {key}")
        require(type(z) is int and 0 <= z < len(zones) and type(row) is int and row >= 0, f"Invalid position for {key}")
        require((z,row) not in occupied, f"Overlapping node {key}")
        occupied.update([key.lower(), (z,row)])
        places[key] = (230 + z*410, 270 + lanes*74 + row*275)
    w, h = 410*len(zones)+50, max(y for x,y in places.values())+152
    m = dict(name=d["name"], w=w,h=h, palette=colors,deviceColors={},bands=[],nodes=[],labels=[],lines=[])
    svg = [f'<svg xmlns="http://www.w3.org/2000/svg" width="{w}" height="{h}" viewBox="0 0 {w} {h}" font-family="Segoe UI, Arial, sans-serif">',
           '<title>'+escape(d["title"])+'</title>']
    def band(x,y,r,b,c):
        m["bands"].append([x,y,r,b,*bytes.fromhex(c)])
        svg.append(f'<rect x="{x}" y="{y}" width="{r-x}" height="{b-y}" fill="#{c}"/>')
    def text(x,y,width,value,pt,color="ink",bold=1,anchor=None,align=1):
        size=round(pt/0.72,2)
        units=sum(1 if east_asian_width(ch) in "WF" else .56 for ch in value)
        require(units*size <= width, f"Shorten this label or widen the layout: {value}")
        m["labels"].append([x,y,width,value,pt,color,bold,anchor,align])
        pos=x+(align-1)*width/2
        mode=["start","middle","end"][align]
        svg.append(f'<text x="{pos}" y="{y+size*.34}" text-anchor="{mode}" font-size="{size}" font-weight="{700 if bold else 400}" fill="#{colors[color]}">{escape(value)}</text>')
    band(0,0,w,h,"FFFFFF")
    title_width=(w-66)*(.53 if d.get("subtitle") else 1)
    text(33+title_width/2,48,title_width,d["title"],24,align=0)
    if d.get("subtitle"):
        text(w-33-(w-66)*.22,48,(w-66)*.44,d["subtitle"],17,"muted",0,align=2)
    for i,zone in enumerate(zones):
        x=30+410*i
        bg,accent=ZONES[i%len(ZONES)]
        band(x,98,x+400,h-25,bg)
        band(x,98,x+400,105,accent)
        text(x+200,148,378,zone,19)
    for n in nodes:
        key=n["id"]
        x,y=places[key]
        master,width,c,path=ICONS[n.get("kind","component")]
        master=n.get("master",master)
        width=n.get("width",width)
        m["nodes"].append([key,n.get("stencil","AZUREENTERPRISE_U"),master,x,y,width])
        if "master" not in n:
            m["deviceColors"][key]=c
        svg.append(f'<path transform="translate({x-44} {y-44}) scale(1.1)" fill="none" stroke="#{colors[c]}" stroke-width="5" stroke-linejoin="round" stroke-linecap="round" d="{path}"/>')
        text(x,y+92,378,n["label"],18,anchor=key)
    pair=lambda e: tuple(sorted((e["from"],e["to"])))
    counts=Counter(map(pair,links))
    used=Counter()
    lane = 0
    for i,e in enumerate(links):
        a,b=e["from"],e["to"]
        require(a in places and b in places and a!=b, f"Invalid endpoints {a}, {b}")
        x,y=places[a]
        u,v=places[b]
        if overpass(e):
            require(y==v==270+lanes*74, "Keep long routes in the top row or split into views")
        require(x!=u or not overpass(e),"Do not set above on same-column links")
        p=pair(e)
        require(counts[p]<=2 and (counts[p]==1 or y==v), "Split parallel diagonal routes into separate views")
        delta=0 if counts[p]==1 else (-1 if used[p]==0 else 1)
        used[p]+=1
        c=e.get("style","primary")
        require(c in ("primary","secondary","planned","muted"), "Unknown link style")
        sign=1 if u>x else -1
        frac=.5-.25*delta
        s=1 if v>y else -1 if v<y else 0
        link_id=f"route_{i}"
        require(link_id not in occupied, "Reserved route ID")
        dash=' stroke-dasharray="12 8"' if c=="planned" else ''
        if x==u or overpass(e):
            if x==u:
                bend=x+146
                start,end=[a,1,.5],[b,1,.5]
                x1,x2=x+60,u+60
                path=f"M{x1} {y} H{bend} V{v} H{x2}"
                angle=180
                y2=v
                label=(bend-103,(y+v)/2+14,188)
                axis="x"
            else:
                bend=230+lane*74
                lane+=1
                start,end=[a,.5,1],[b,.5,1]
                x2,y2=u,v-53
                path=f"M{x} {y-53} V{bend} H{u} V{y2}"
                angle=90
                label=((x+u)/2,bend-25,abs(u-x)-60)
                axis="y"
            m["lines"].append([start,end,c,2,2 if c=="planned" else 1,13,bend,link_id,axis])
            svg.append(f'<path d="{path}" stroke="#{colors[c]}" fill="none" stroke-width="3"{dash}/>')
            svg.append(f'<path transform="translate({x2} {y2}) rotate({angle})" d="M0 0L-15 -6V6Z" fill="#{colors[c]}"/>')
            if e.get("label"):
                text(*label,e["label"],15,c,1,link_id)
            continue
        m["lines"].append([[a,(1+sign)/2,frac-.29*s],[b,(1-sign)/2,frac+.29*s],c,2,2 if c=="planned" else 1,13,None,link_id])
        if delta:
            m["lines"][-1].extend(["parallel",delta*21])
        x1,x2=x+sign*61,u-sign*61
        y1,y2=y+delta*23+s*31,v+delta*23-s*31
        dash=' stroke-dasharray="12 8"' if c=="planned" else ''
        svg.append(f'<path d="M{x1} {y1} L{x2} {y2}" stroke="#{colors[c]}" stroke-width="3"{dash}/>')
        angle=math.degrees(math.atan2(y2-y1,x2-x1))
        svg.append(f'<path transform="translate({x2} {y2}) rotate({angle})" d="M0 0L-15 -6V6Z" fill="#{colors[c]}"/>')
        if e.get("label"):
            offset=(delta*52 if delta else -28) if not s else -74
            text((x+u)/2,(y+v)/2+offset,268,e["label"],15,c,1,link_id)
    return m, "\n".join(svg+["</svg>",""])


def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument("model",type=Path)
    parser.add_argument("output",type=Path)
    args=parser.parse_args()
    raw=args.model.read_text(encoding="utf-8-sig")
    import ipaddress
    for addr in re.findall(r"(?<![0-9.])(?:[0-9]{1,3}[.]){3}[0-9]{1,3}(?![0-9.])", raw):
        require(not ipaddress.IPv4Address(addr).is_global, "Replace public IPs with documentation addresses")
    m,svg=build(json.loads(raw))
    args.output.mkdir(parents=True,exist_ok=True)
    files={args.output/(m["name"]+".svg"):svg,
           args.output/(m["name"]+".visio.json"):json.dumps(m,ensure_ascii=False,indent=2)}
    require(not any(f.exists() for f in files),"Choose a fresh output directory")
    for f,content in files.items():
        f.write_text(content,encoding="utf8")
        print(f)


if __name__=="__main__":
    main()
