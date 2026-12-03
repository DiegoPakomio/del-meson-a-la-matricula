# Build del PDF, export y toolchain

Cada comando está etiquetado con el archivo al que aplica. Las versiones viejas del manuscrito y sus builds
se borraron el 2026-10-05; siguen en el historial de git.

## Una sola fuente

- `papers/manuscrito.md` es la fuente única del manuscrito vigente.
- `papers/manuscrito.tex` y `papers/manuscrito.pdf` son **artefactos generados** por los comandos de abajo. El `.tex`
  está gitignored; el `.pdf` se versiona desde el 2026-10-13 (al recompilar, commitearlo). No los edites: cualquier
  cambio se pierde en el próximo build.

## Manuscrito vigente — `papers/manuscrito.md`

Desde `papers/`:

```bash
pandoc manuscrito.md -s --pdf-engine=xelatex -V geometry:margin=2.54cm -V fontsize=11pt --resource-path=. -o manuscrito.pdf
```

- Los flags `geometry:margin=2.54cm` y `fontsize=11pt` son los que dan el look LaTeX que Diego
  quiere. Sin ellos se ve feo.
- Se compila **sin** `-V mainfont`: usa el default de xelatex, que es Latin Modern.
- **No lleva `-H _header.tex`.** Los símbolos van en modo matemático inline dentro del `.md`
  (`$\approx$`, `$\to$`, `$\times$`) y el preámbulo (float, daga del autor, `\renewcommand{\abstractname}{Resumen}`)
  vive en el `header-includes` del YAML.
- Regla de pandoc a respetar al editar: `$...$` no se toma como math si lo sigue un dígito pegado,
  así que el número va DENTRO, por ejemplo `$\approx 327$`.
- Figuras referenciadas como `../output/figuras/x.png`.

## Export a Overleaf — `papers/manuscrito.md`

Desde `papers/`:

```bash
pandoc manuscrito.md -s --pdf-engine=xelatex -V geometry:margin=2.54cm -V fontsize=11pt -o manuscrito.tex
```

Después reescribí `../output/figuras/` → `figuras/` en el `.tex`. Subí a Overleaf el `manuscrito.tex`
más una carpeta `figuras/` con los PNG que referencia, y compilá con XeLaTeX.

Forma empaquetada (2026-09-16): `papers/overleaf/` con `manuscrito.tex`, `figuras/` y un `latexmkrc`
con `$pdf_mode = 5;`, que obliga a Overleaf a compilar con XeLaTeX sin tocar la configuración del
proyecto. Se comprime en `papers/manuscrito_overleaf.zip` y en Overleaf se abre con New Project →
Upload Project. Ojo al comprimir desde Windows PowerShell 5.1: `Compress-Archive` escribe las rutas
internas con `\` y la carpeta `figuras/` puede no reconocerse; armar el zip con
`System.IO.Compression` y rutas con `/`. Antes de entregar, compilar una copia con `xelatex` dos
veces. Carpeta y zip están gitignored.

## Toolchain (verificado 2026-08-19, actualizado 2026-10-05)

- El proyecto usa **renv** (R 4.6.1 desde el 2026-09-30, renv 1.2.3). `.Rprofile` lo activa solo al
  correr desde la raíz del proyecto. `fixest` 0.14.2 entró al lock el 2026-09-30 (script 79).
- **Rscript** no está en PATH. Vive en `C:\Users\diego\AppData\Local\Programs\R\R-4.6.1\bin\Rscript.exe`.
  Desde la terminal Bash: `"/c/Users/diego/AppData/Local/Programs/R/R-4.6.1/bin/Rscript.exe" scripts/NN_x.R`,
  con el directorio de trabajo en la raíz del proyecto.
- **pandoc** en `C:\Program Files\RStudio\resources\app\bin\quarto\bin\tools\pandoc.exe`. No está en
  PATH y no soporta `--keep-tex`.
- **xelatex** vía TinyTeX en `C:\Users\diego\AppData\Roaming\TinyTeX\bin\windows`. Reporta
  "TeX Live 2026", no trae `newunicodechar` y `tlmgr` no instala sin auto-update. No lo toques.
- Para inspeccionar el layout del PDF: R `pdftools::pdf_convert(...)` a PNG, o Inkscape
  (`C:\Program Files\Inkscape\bin\inkscape.com`). Poppler/pdftoppm no están instalados.

## Trampas conocidas al correr R desde Bash

- En la herramienta Bash de Claude Code, los heredocs pierden las barras invertidas dobles: `\\` llega como `\`. Un
  script de Python escrito así deja los acentos del `.bib` sin su barra (`\'` pasa a `'`) o mete un carácter de
  retroceso en el `.md` (`\\b` pasa a `\b`). Los scripts con barras se escriben como archivo y después se corren
  (verificado el 2026-10-19). Después de editar el `.md` o el `.bib`, revisar que no haya caracteres de control.
- `Rscript -e` con tildes en el código puede caerse (segfault). Con nombres con tilde, escribir un `.R` y correrlo.
- En heredocs, las rutas de Windows con `\` rompen los strings de R. Usar `cygpath -m` para pasar rutas
  con `/`, y patrones como `"[.]csv$"` en vez de `"\\.csv$"`.
- Los Archivo D del DEMRE cambian de esquema: 8 preferencias hasta 2011 y 10 desde 2012; nombres
  `PTJE_PREF01` hasta 2017 y `PTJE_PREF_01` después; puntajes en centésimas (59719) hasta 2017 y con coma
  decimal (588,55) desde 2018. El lector del script 84 resuelve las tres cosas.
- Leer los 13 Archivo D tarda varios minutos: correr esos scripts en segundo plano.
- Los CSV de titulados del MINEDUC (versión 20250718) vienen en UTF-8. Leídos con `encoding = "Latin1"`, los valores
  con tilde ("Técnico de Nivel Superior", "Técnico en Farmacia") no coinciden con los filtros y el resultado sale
  vacío sin error. Los filtros que solo usan texto sin tildes ("Pregrado", "Profesional Con Licenciatura") no se
  afectan. Verificado el 2026-10-05 (script 95).
- Rscript no está en el PATH de Bash: usar la ruta completa de la sección Toolchain.
- Para ver un PDF escaneado (sin texto), `pdftools::pdf_convert()` en R lo pasa a PNG; `pdftoppm` no está instalado.
- **Bajar archivos del portal del DEMRE** (`portal-transparencia.demre.cl/portal-base-datos`): la página usa reCAPTCHA
  v3 invisible, que corre solo en el navegador sin pedir nada. Se elige el Proceso en el menú, BUSCAR, y DESCARGAR
  abre una URL firmada de `uploads.demre.cl` válida por una hora; desde el panel del navegador de Claude, esa URL se
  baja con `curl` a `data/raw/demre/_rar/` y se descomprime con 7-Zip (`C:\Program Files\7-Zip\7z.exe`). El menú de
  procesos va de 2027 a 2008 (no hay 2007). No se llama a la API del portal por fuera de la página.

## Consistencia numérica al embeber tablas

El manuscrito usa coma decimal y punto de miles (español). Los `.tex`/`.md` que generan los scripts
21 y 27 salen en formato inglés: al embeberlos en el `.md` hay que reformatearlos a mano.
