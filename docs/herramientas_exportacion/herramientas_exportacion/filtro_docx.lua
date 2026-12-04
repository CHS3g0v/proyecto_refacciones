-- Filtro de pandoc para exportar los entregables Markdown a Word (.docx):
--  * convierte <div style="page-break-after: always;"></div> en un salto de página real
--  * centra los párrafos de la portada (bloque <div align="center"> ... </div>) con el estilo "Portada"
function Blocks(blocks)
  local out = pandoc.List()
  local centrado = false
  for _, b in ipairs(blocks) do
    if b.t == 'RawBlock' and b.format == 'html' then
      if b.text:find('page%-break%-after') then
        out:insert(pandoc.RawBlock('openxml', '<w:p><w:r><w:br w:type="page"/></w:r></w:p>'))
      elseif b.text:find('<div align="center">', 1, true) then
        centrado = true
      elseif b.text:find('^%s*</div>') then
        centrado = false
      else
        out:insert(b)
      end
    elseif centrado and (b.t == 'Para' or b.t == 'Plain') then
      out:insert(pandoc.Div({b}, pandoc.Attr('', {}, {['custom-style'] = 'Portada'})))
    else
      out:insert(b)
    end
  end
  return out
end
