"""Crea plantilla_docx.docx a partir de la plantilla por defecto de pandoc, agregando el estilo 'Portada'."""
import subprocess
from docx import Document
from docx.enum.style import WD_STYLE_TYPE
from docx.enum.text import WD_ALIGN_PARAGRAPH
from docx.shared import Pt

subprocess.run(["pandoc", "-o", "plantilla_base.docx", "--print-default-data-file", "reference.docx"], check=True)
d = Document("plantilla_base.docx")
est = d.styles.add_style("Portada", WD_STYLE_TYPE.PARAGRAPH)
est.base_style = d.styles["Normal"]
est.paragraph_format.alignment = WD_ALIGN_PARAGRAPH.CENTER
est.paragraph_format.space_after = Pt(10)
est.font.size = Pt(14)
d.save("plantilla_docx.docx")
print("plantilla_docx.docx lista")
