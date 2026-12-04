#!/usr/bin/env python3
"""
Exporta los entregables Markdown a Word (.docx) con pandoc y mejora las tablas.

Uso (desde la carpeta docs/ del proyecto, con pandoc y python-docx instalados):
    python herramientas/exportar_docx.py

Requisitos: pandoc 3.x, python-docx (pip install python-docx).
Si se insertan imágenes en el Markdown (img/...), ejecutar desde docs/ para que las rutas relativas resuelvan.
"""
import os
import re
import subprocess
import sys
import zipfile

from docx import Document
from docx.oxml import OxmlElement
from docx.oxml.ns import qn
from docx.shared import Inches, Pt

AQUI = os.path.dirname(os.path.abspath(__file__))
DOCS = os.environ.get("DOCS_DIR", os.getcwd())
PLANTILLA = os.path.join(AQUI, "plantilla_docx.docx")
FILTRO = os.path.join(AQUI, "filtro_docx.lua")

ENTREGAS = [
    ("ENTREGA_FBD_RefaccionesTextilNet",
     "Refacciones TextilNet - Entregable de Fundamentos de Base de Datos (AEF-1031)"),
    ("ENTREGA_AMSI_RefaccionesTextilNet",
     "Refacciones TextilNet - Entregable de Análisis y Modelado de Sistemas de Información (IFE-1005)"),
]


def pandoc(base):
    md = os.path.join(DOCS, base + ".md")
    out = os.path.join(DOCS, base + ".docx")
    cmd = ["pandoc", md, "-f", "gfm", "-t", "docx", "-o", out,
           "--lua-filter", FILTRO, "--reference-doc", PLANTILLA,
           "--resource-path", DOCS, "-M", "lang=es-MX"]
    r = subprocess.run(cmd, capture_output=True, text=True)
    if r.returncode != 0:
        print(r.stderr)
        sys.exit(1)
    if r.stderr.strip():
        print("  avisos de pandoc:", r.stderr.strip()[:300])
    return md, out


def bordes(tabla):
    tblPr = tabla._tbl.tblPr
    for viejo in tblPr.findall(qn("w:tblBorders")):
        tblPr.remove(viejo)
    b = OxmlElement("w:tblBorders")
    for lado in ("top", "left", "bottom", "right", "insideH", "insideV"):
        e = OxmlElement(f"w:{lado}")
        e.set(qn("w:val"), "single")
        e.set(qn("w:sz"), "4")
        e.set(qn("w:space"), "0")
        e.set(qn("w:color"), "808080")
        b.append(e)
    tblPr.append(b)


def sombrear(celda, color="D9E2F3"):
    tcPr = celda._tc.get_or_add_tcPr()
    for viejo in tcPr.findall(qn("w:shd")):
        tcPr.remove(viejo)
    shd = OxmlElement("w:shd")
    shd.set(qn("w:val"), "clear")
    shd.set(qn("w:color"), "auto")
    shd.set(qn("w:fill"), color)
    tcPr.append(shd)


def anchos(tabla, ancho_total):
    """Reparte el ancho de columnas (EMU). Cada columna recibe como mínimo lo que necesita su palabra
    más larga (con tope) y el resto se reparte según cuánto texto suele llevar."""
    W = ancho_total / 12700.0                      # puntos
    filas = tabla.rows
    n = len(filas[0].cells)
    minimos, preferidos = [], []
    for j in range(n):
        cab = filas[0].cells[j].text
        cuerpo = [filas[i].cells[j].text for i in range(1, len(filas))] or [""]
        token = max([len(w) for t in cuerpo + [cab] for w in t.split()] + [3])
        token_cab = max([len(w) for w in cab.split()] + [3])
        prom = sum(len(t) for t in cuerpo) / max(len(cuerpo), 1)
        minimo = max(min(token, 16) * 5.3, token_cab * 5.6) + 10
        preferido = max(min(prom, 120) * 4.3 + 10, minimo)
        minimos.append(minimo)
        preferidos.append(preferido)
    if sum(minimos) >= W:
        res = [m * W / sum(minimos) for m in minimos]
    elif sum(preferidos) <= W:
        res = [p * W / sum(preferidos) for p in preferidos]
    else:
        exceso = [p - m for p, m in zip(preferidos, minimos)]
        sobra = W - sum(minimos)
        res = [m + sobra * e / sum(exceso) for m, e in zip(minimos, exceso)]
    return [int(r * 12700) for r in res]


def mejorar(path, titulo):
    d = Document(path)
    sec = d.sections[0]
    # Carta con márgenes laterales de 2 cm (se fijan explícitamente por si la plantilla no los define)
    sec.page_width, sec.page_height = Inches(8.5), Inches(11)
    sec.left_margin = sec.right_margin = Inches(0.8)
    sec.top_margin = sec.bottom_margin = Inches(1)
    ancho_total = int(sec.page_width - sec.left_margin - sec.right_margin)
    for t in d.tables:
        bordes(t)
        t.autofit = False
        tblPr = t._tbl.tblPr
        for viejo in tblPr.findall(qn("w:tblLayout")):
            tblPr.remove(viejo)
        lay = OxmlElement("w:tblLayout")
        lay.set(qn("w:type"), "fixed")
        tblPr.append(lay)
        for viejo in tblPr.findall(qn("w:tblW")):
            tblPr.remove(viejo)
        w = OxmlElement("w:tblW")
        w.set(qn("w:w"), str(ancho_total // 635))  # EMU -> twips (1 twip = 635 EMU)
        w.set(qn("w:type"), "dxa")
        tblPr.append(w)
        medidas = anchos(t, ancho_total)
        grid = t._tbl.tblGrid
        for gc, m in zip(grid.findall(qn("w:gridCol")), medidas):
            gc.set(qn("w:w"), str(m // 635))
        for i, fila in enumerate(t.rows):
            for celda, m in zip(fila.cells, medidas):
                celda.width = m
                for p in celda.paragraphs:
                    for r in p.runs:
                        r.font.size = Pt(8.5)
                        if i == 0:
                            r.font.bold = True
                if i == 0:
                    sombrear(celda)
            if i == 0:
                trPr = fila._tr.get_or_add_trPr()
                if trPr.find(qn("w:tblHeader")) is None:
                    trPr.append(OxmlElement("w:tblHeader"))
    d.core_properties.title = titulo
    d.core_properties.author = "Christian Alonso Segovia Ambriz"
    d.core_properties.language = "es-MX"
    d.save(path)


def contar_md(md):
    texto = open(md, encoding="utf-8").read()
    sep = re.compile(r"^\|(\s*:?-+:?\s*\|)+\s*$")
    lineas = texto.split("\n")
    tablas = sum(1 for i, l in enumerate(lineas) if sep.match(l) and i > 0 and lineas[i - 1].startswith("|"))
    return texto, tablas


def verificar(md, docx):
    texto, tablas_md = contar_md(md)
    d = Document(docx)
    z = zipfile.ZipFile(docx)
    xml = z.read("word/document.xml").decode("utf-8")
    anclas = set(re.findall(r'<w:hyperlink [^>]*w:anchor="([^"]+)"', xml))
    marcas = set(re.findall(r'<w:bookmarkStart [^>]*w:name="([^"]+)"', xml))
    mermaid_md = len(re.findall(r"^```mermaid", texto, flags=re.M))
    flow = len(re.findall(r"(?:flowchart|sequenceDiagram|classDiagram)\b", " ".join(p.text for p in d.paragraphs)))
    comentarios_md = len(re.findall(r"^```sql", texto, flags=re.M)) + len(re.findall(r"^```powershell", texto, flags=re.M))
    estilo_codigo = sum(1 for p in d.paragraphs if p.style.name in ("Source Code", "SourceCode"))
    saltos = xml.count('w:br w:type="page"')
    print(f"  tablas: md={tablas_md}, docx={len(d.tables)}  {'OK' if tablas_md == len(d.tables) else 'FALLA'}")
    print(f"  bloques mermaid en md={mermaid_md}; declaraciones de diagrama presentes en docx={flow}  "
          f"{'OK' if flow >= mermaid_md else 'FALLA'}")
    print(f"  bloques sql/powershell en md={comentarios_md}; párrafos de código en docx={estilo_codigo}")
    print(f"  enlaces internos={len(anclas)}, todos con marcador: "
          f"{'OK' if anclas <= marcas else 'FALLA ' + str(sorted(anclas - marcas)[:5])}")
    print(f"  saltos de página={saltos}, portada centrada={'Portada' in {p.style.name for p in d.paragraphs}}")
    ok = tablas_md == len(d.tables) and flow >= mermaid_md and anclas <= marcas
    return ok


if __name__ == "__main__":
    todo = True
    for base, titulo in ENTREGAS:
        print(base)
        md, out = pandoc(base)
        mejorar(out, titulo)
        todo = verificar(md, out) and todo
        print(f"  -> {out} ({os.path.getsize(out)//1024} KB)")
    sys.exit(0 if todo else 1)
