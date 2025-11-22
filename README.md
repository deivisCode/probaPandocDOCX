## Filtro de Pandoc para extraer termos dun dicionario

> [!IMPORTANT]
> Esto é un programa para filtrar unha mostra de contido dun dicionario (.DOCX)
> baixo Copyright. Non se comparte dito contido agás un par de liñas de exemplo
> do resultado.

Esto é un filtro de Lua para Pandoc. Lee un arquivo `.DOCX` e devolve unha
táboa como (contido acurtado):

```csv
"Lagrange, ecuacións de"," Conxunto de ecuacións, formuladas por J. L. Lagrange (1736-1813) ...."
"Lagrange, puntos de"," Puntos particulares para os que se pode ... "
"lagrangiano"," Sb. L. Función empregada en mecánica analítica para  ..."
```

Termos con varias definición salen repetidos, cada vez cunha acepción diferente.

Tamén se xera o AST nativo do documento, útil para depurar

Rulado con Pandoc en Ubuntu 24.04.1 LTS

```
pandoc 3.1.3
Features: -server +lua
Scripting engine: Lua 5.4
```
