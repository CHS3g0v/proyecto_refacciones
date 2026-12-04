# Exportación de los entregables a Word

Sirve para volver a generar los `.docx` después de editar los `.md` (por ejemplo, al insertar capturas).

1. Instalar pandoc 3.x (en Windows: `winget install JohnMacFarlane.Pandoc`) y `pip install python-docx`.
2. Copiar esta carpeta a `docs/` (o a cualquier lugar) y ejecutar **desde `docs/`**:

```
python herramientas_exportacion/exportar_docx.py
```

Genera `ENTREGA_FBD_RefaccionesTextilNet.docx` y `ENTREGA_AMSI_RefaccionesTextilNet.docx` junto a los `.md`
y revisa que el número de tablas, los bloques de código y los enlaces internos coincidan con el Markdown.

Para insertar una imagen, quitar el comentario `<!-- ... -->` del marcador y apuntar la ruta a un archivo existente
(por ejemplo `docs/img/diagrama_er.png`). Los bloques `mermaid` aparecen como código en Word, no como diagrama dibujado.
