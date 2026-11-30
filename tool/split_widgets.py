"""Divide una pantalla grande en dos archivos sin cambiar el código.

Mueve los widgets privados de apoyo (clases que empiezan con "_" y que
no son el State de un widget público del mismo archivo) a un archivo
`<nombre>_parts.dart` con `part of`. Como las partes comparten la misma
biblioteca de Dart, lo privado sigue siendo visible y nada cambia.

Uso:
    python3 tool/split_widgets.py lib/features/.../pantalla.dart [...]
"""

import re
import sys
from pathlib import Path

DECL = re.compile(r"^(abstract\s+|final\s+|sealed\s+|base\s+)?(class|enum|extension|typedef|mixin)\s+(\w+)")


def split(path: Path) -> None:
    text = path.read_text(encoding="utf-8")
    lines = text.split("\n")

    # Índices donde empieza cada declaración de nivel superior.
    starts = [i for i, line in enumerate(lines) if DECL.match(line)]
    if not starts:
        return

    # Incluir el bloque de comentarios justo arriba de cada declaración.
    def block_start(i: int) -> int:
        j = i
        while j > 0 and (lines[j - 1].startswith("//") or lines[j - 1].startswith("///")
                         or lines[j - 1].startswith("@")):
            j -= 1
        return j

    segments = []
    bounds = [block_start(i) for i in starts] + [len(lines)]
    header_end = bounds[0]
    for k, i in enumerate(starts):
        name = DECL.match(lines[i]).group(3)
        segments.append((name, bounds[k], bounds[k + 1]))

    public = {name for name, _, _ in segments if not name.startswith("_")}

    def keep(name: str) -> bool:
        if not name.startswith("_"):
            return True
        # El State de un widget público se queda junto a él.
        return name.endswith("State") and name[1:-5] in public

    kept = [s for s in segments if keep(s[0])]
    moved = [s for s in segments if not keep(s[0])]

    if not moved:
        print(f"{path}: nada que mover")
        return

    part_name = path.stem + "_parts.dart"
    part_path = path.with_name(part_name)

    header = "\n".join(lines[:header_end]).rstrip() + "\n"

    # Insertar la directiva `part` después del último import.
    header_lines = header.split("\n")
    last_import = max(
        (n for n, l in enumerate(header_lines) if l.startswith("import ") or l.startswith("export ")),
        default=-1,
    )
    # Un import puede ocupar varias líneas hasta el ';'.
    n = last_import
    while n >= 0 and not header_lines[n].rstrip().endswith(";"):
        n += 1
    header_lines.insert(n + 1, f"\npart '{part_name}';")
    header = "\n".join(header_lines)

    main_body = "".join("\n".join(lines[a:b]).rstrip() + "\n\n" for _, a, b in kept)
    part_body = "".join("\n".join(lines[a:b]).rstrip() + "\n\n" for _, a, b in moved)

    path.write_text(header.rstrip() + "\n\n" + main_body.rstrip() + "\n", encoding="utf-8")
    part_path.write_text(
        f"part of '{path.name}';\n\n"
        "// Widgets de apoyo de la pantalla, separados para que el archivo\n"
        "// principal sea más fácil de leer. Comparten la misma biblioteca,\n"
        "// así que lo privado (_) sigue siendo visible entre ambos.\n\n"
        + part_body.rstrip()
        + "\n",
        encoding="utf-8",
    )
    print(f"{path}: {len(moved)} declaraciones movidas a {part_name}")


if __name__ == "__main__":
    for arg in sys.argv[1:]:
        split(Path(arg))
