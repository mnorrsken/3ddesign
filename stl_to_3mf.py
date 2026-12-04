#!/usr/bin/env python3
"""Pack STL files into one 3MF for Bambu Studio, as one object with one part
per STL. Part 1 gets filament 1, part 2 gets filament 2, and so on.

Usage: stl_to_3mf.py out.3mf part1.stl part2.stl ...

The STL files must be ASCII (what OpenSCAD writes) and share one coordinate system.
"""
import os
import re
import sys
import zipfile
from xml.sax.saxutils import quoteattr

CONTENT_TYPES = """<?xml version="1.0" encoding="UTF-8"?>
<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">
 <Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>
 <Default Extension="model" ContentType="application/vnd.ms-package.3dmanufacturing-3dmodel+xml"/>
</Types>
"""

RELS = """<?xml version="1.0" encoding="UTF-8"?>
<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">
 <Relationship Target="/3D/3dmodel.model" Id="rel-1" Type="http://schemas.microsoft.com/3dmanufacturing/2013/01/3dmodel"/>
</Relationships>
"""

VERTEX = re.compile(r"vertex\s+(\S+)\s+(\S+)\s+(\S+)")


def read_stl(path):
    """Return (vertices, triangles) with shared vertices merged."""
    with open(path) as f:
        coords = VERTEX.findall(f.read())
    if not coords or len(coords) % 3:
        sys.exit(f"{path}: not an ASCII STL")
    index = {}
    corners = [index.setdefault(c, len(index)) for c in coords]
    triangles = [corners[i:i + 3] for i in range(0, len(corners), 3)]
    return list(index), triangles


def mesh_object(obj_id, vertices, triangles):
    out = [f'  <object id="{obj_id}" type="model">\n   <mesh>\n    <vertices>\n']
    out += [f'     <vertex x="{x}" y="{y}" z="{z}"/>\n' for x, y, z in vertices]
    out.append("    </vertices>\n    <triangles>\n")
    out += [f'     <triangle v1="{a}" v2="{b}" v3="{c}"/>\n' for a, b, c in triangles]
    out.append("    </triangles>\n   </mesh>\n  </object>\n")
    return "".join(out)


def main():
    if len(sys.argv) < 3:
        sys.exit(__doc__)
    out_path, stl_paths = sys.argv[1], sys.argv[2:]
    title = os.path.splitext(os.path.basename(out_path))[0]
    parent_id = len(stl_paths) + 1

    model = [
        '<?xml version="1.0" encoding="UTF-8"?>\n'
        '<model unit="millimeter" xml:lang="en-US"'
        ' xmlns="http://schemas.microsoft.com/3dmanufacturing/core/2015/02"'
        ' xmlns:BambuStudio="http://schemas.bambulab.com/package/2021">\n'
        ' <metadata name="Application">BambuStudio-02.08.02.61</metadata>\n'
        ' <metadata name="BambuStudio:3mfVersion">1</metadata>\n'
        ' <resources>\n'
    ]
    settings = [
        '<?xml version="1.0" encoding="UTF-8"?>\n<config>\n'
        f'  <object id="{parent_id}">\n'
        f'    <metadata key="name" value={quoteattr(title)}/>\n'
        '    <metadata key="extruder" value="1"/>\n'
    ]
    components = []
    for n, path in enumerate(stl_paths, start=1):
        model.append(mesh_object(n, *read_stl(path)))
        components.append(f'    <component objectid="{n}" transform="1 0 0 0 1 0 0 0 1 0 0 0"/>\n')
        name = os.path.splitext(os.path.basename(path))[0]
        settings.append(
            f'    <part id="{n}" subtype="normal_part">\n'
            f'      <metadata key="name" value={quoteattr(name)}/>\n'
            '      <metadata key="matrix" value="1 0 0 0 0 1 0 0 0 0 1 0 0 0 0 1"/>\n'
            f'      <metadata key="extruder" value="{n}"/>\n'
            '    </part>\n'
        )
    model.append(
        f'  <object id="{parent_id}" type="model">\n   <components>\n'
        + "".join(components)
        + '   </components>\n  </object>\n'
        ' </resources>\n'
        ' <build>\n'
        f'  <item objectid="{parent_id}" transform="1 0 0 0 1 0 0 0 1 0 0 0" printable="1"/>\n'
        ' </build>\n</model>\n'
    )
    settings.append(
        '  </object>\n'
        '  <plate>\n'
        '    <metadata key="plater_id" value="1"/>\n'
        '    <metadata key="plater_name" value=""/>\n'
        '    <metadata key="locked" value="false"/>\n'
        '    <model_instance>\n'
        f'      <metadata key="object_id" value="{parent_id}"/>\n'
        '      <metadata key="instance_id" value="0"/>\n'
        '    </model_instance>\n'
        '  </plate>\n'
        '</config>\n'
    )

    with zipfile.ZipFile(out_path, "w", zipfile.ZIP_DEFLATED) as z:
        z.writestr("[Content_Types].xml", CONTENT_TYPES)
        z.writestr("_rels/.rels", RELS)
        z.writestr("3D/3dmodel.model", "".join(model))
        z.writestr("Metadata/model_settings.config", "".join(settings))


if __name__ == "__main__":
    main()
