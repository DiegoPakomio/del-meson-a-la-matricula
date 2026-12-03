# Prensa sobre la Ley de Fármacos y el químico farmacéutico, 2013-2015 (ruta B)

Protocolo fijado el 2026-09-18, ANTES de buscar. Los resultados van al final, en una sección aparte.

## Por qué

El eslabón más débil de la cadena es el paso del retorno a los postulantes. Google Trends (hallazgo 1ah)
mostró que el interés por buscar la carrera empieza a subir a mediados de 2013, durante el trámite final
de la ley, y no con su publicación (14-02-2014). El paper dice que la primera fase de la demanda (admisiones
2015 y 2016) es consistente con "la visibilidad de la exigencia y de su fiscalización", pero sin datos que
lo muestren. La prensa puede decir si esa visibilidad existió y cuándo.

## Preguntas

1. **Trámite (enero de 2013 a febrero de 2014).** ¿La cobertura de la ley mencionaba la exigencia de un
   químico farmacéutico durante todo el horario? ¿Desde qué fecha?
2. **Fase 1 (marzo de 2014 a enero de 2016).** ¿Hubo notas sobre la exigencia, su fiscalización, cierres de
   farmacias por falta de QF, escasez o demanda de QF, contratación o sueldos? ¿Con qué frecuencia y cuándo?
3. **En contra.** ¿Hubo notas que digan que las farmacias ya cumplían, que no faltaban QF o que la exigencia
   no se aplicaría? Se buscan con el mismo esfuerzo y se reportan igual.

## Clasificación de cada nota (una nota puede tener más de una)

- **A. Exigencia:** menciona que las farmacias deberán (o deben) tener un químico farmacéutico durante todo
  el horario, en forma permanente o "en el mesón".
- **B. Mercado laboral de QF:** escasez, déficit o falta de QF; demanda o contratación de QF; sueldos de QF.
- **C. Fiscalización:** sumarios, multas, prohibiciones o cierres por ausencia del QF.
- **D. Carrera:** interés por estudiar QF, postulaciones o matrícula, vinculado a la ley o al mercado laboral.
- **E. En contra:** que las farmacias ya cumplían, que no faltan QF o que la exigencia no se aplicaría.
- Una nota sobre la ley que no toca nada de lo anterior (precios, bioequivalencia, venta en góndola, colusión)
  se registra como **"ley sin QF"**. Sirve para medir qué fracción de la cobertura hablaba del QF.

Se registra: medio, fecha de publicación, título, URL (original y del archivo), categorías y una cita corta
que respalde cada categoría.

## Dónde y cómo

1. **Índices del Internet Archive (sistemático).** Para los medios del séptimo barrido (Emol, La Tercera,
   BioBío, Cooperativa, 24horas, T13, CNN Chile, El Mostrador, El Dínamo, La Segunda, Publimetro, Pulso,
   Qué Pasa, Radio U. de Chile), se piden las URL capturadas entre enero de 2013 y enero de 2016 cuya
   dirección contenga "farmac" o "quimico". Se revisa cada una que sea una nota (no portadas ni
   etiquetas).
2. **Buscador web (complementario, no sistemático).** Frases como "químico farmacéutico" junto a "todo el
   horario", "Ley de Fármacos", "faltan químicos farmacéuticos", "déficit de químicos farmacéuticos",
   "sueldo químico farmacéutico", en los mismos años. Cada nota encontrada así se marca como "buscador",
   para no mezclarla en el conteo sistemático.
3. **Comunicados oficiales del trámite** (Senado, Cámara, Ministerio de Salud, ISP, Colegio de Químicos
   Farmacéuticos), marcados como "institucional".

## Qué se puede concluir y qué no

- El conteo sistemático (punto 1) permite decir si la exigencia apareció en la prensa antes de la
  publicación de la ley y con qué frecuencia, en relación con el total de notas sobre la ley.
- Ninguna nota muestra que los postulantes la leyeran. Lo que la prensa puede dar es la existencia y la
  fecha de la señal, no su efecto.
- Si la exigencia no aparece en la prensa antes de febrero de 2014, la lectura de "anticipación" del
  hallazgo 1ah queda sin respaldo y se dice así.

---

## Resultados (2026-09-18, scripts 62 y 63)

### Cómo se hizo

- **Índices del Internet Archive:** 19 prefijos de 14 medios, un año por consulta (la consulta mensual
  daba exactamente las mismas notas y el archivo limitaba la velocidad). 75 consultas, 0 fallas, 2.727
  direcciones con "farmac" o "quimic". Con las reglas del script 62 quedan 1.254 notas en el universo, de
  las que se bajó la copia archivada de 1.109. Entre enero de 2013 y enero de 2016 hay 863 notas
  distintas (una por medio, fecha y título).
- **Lectura:** se leyeron las frases que nombran al químico farmacéutico o que hablan de horario o
  permanencia junto a "farmacia" o "químico", en las 128 notas que las tienen (169 registros, porque un medio publica a veces la misma nota en dos direcciones). La clasificación está en
  `data/processed/prensa_ley_farmacos_clasificacion.tsv`. Al leer se precisó la categoría A: exige que la
  nota diga que el QF debe estar PRESENTE (todo el horario, permanentemente, siempre, en el local,
  "presencia"). "Deben contar con un QF" sin presencia se registró aparte (R).
- **Verificación del resultado negativo:** se buscó en el texto completo de las 306 copias anteriores al
  14-02-2014 "farmacéutico" a menos de 160 caracteres de "horario", "permanente", "siempre", "presente" o
  "jornada". La única coincidencia real es la nota de Emol del 16-08-2013 sobre farmacias de turno, ya
  clasificada como C.

### Qué salió (notas distintas)

| Categoría | Trámite (2013 a 13-02-2014) | Fase 1 (14-02-2014 a 01-2016) |
|---|---|---|
| Notas del universo | 254 | 609 |
| Notas que tratan de la ley (texto / dirección) | 101 / 83 | 166 / 92 |
| Nombran al QF | 23 | 93 |
| **A. Exigencia de presencia del QF** | **0** | **17** |
| R. Rol del QF en la ley, sin presencia | 4 | 1 |
| C. Fiscalización por ausencia del QF | 3 | 29 |
| B1. Mercado laboral del QF (contratación, sueldo, condiciones) | 0 | 10 |
| B2. Paro de QF del sector público (Ley 19.664) | 0 | 11 |
| D. Carrera | 0 | 0 |
| E. En contra | 0 | 0 |

Por semestre (A / C / B1): 2013-S1 0/1/0; 2013-S2 0/2/0; 2014-S1 1/1/0; 2014-S2 2/7/0; 2015-S1 3/5/1;
2015-S2 10/15/8; enero de 2016 1/1/1.

### Respuestas

1. **Trámite.** Ninguna nota de prensa anterior a la publicación dice que las farmacias deberán tener al
   químico farmacéutico durante todo el horario, aunque entre 83 y 101 notas hablan de la ley. La
   cobertura del trámite trató de precios, bioequivalentes, venta en supermercados y el lobby de la
   industria. El QF aparece como fuente o gremio, y en cuatro notas de diciembre de 2013 y enero de 2014
   con un rol en la ley (director técnico, dispensación, fraccionamiento) sin exigencia de presencia. La
   exigencia aparece antes de la publicación solo en una fuente institucional hallada con el buscador (no
   sistemática): la nota del Senado del 28-12-2013, "Los cambios que trae la ley de Fármacos", dice que la
   ley obliga a las farmacias "a funcionar permanentemente con un químico farmacéutico". Lo que sí aparece
   en 2013 es la fiscalización con la norma anterior: el 22-06-2013 (La Segunda) y el 15 y 16-08-2013
   (Cooperativa y Emol), sumarios y un cierre por ausencia del QF en farmacias de turno. **La lectura de
   "anticipación" del hallazgo 1ah queda sin respaldo en la prensa**: el alza de las búsquedas a mediados de
   2013 no va acompañada de notas sobre la exigencia. Coincide, eso sí, con las notas de agosto de 2013
   sobre sumarios por ausencia del QF, que son un solo episodio y no alcanzan para atribuirle el alza.
2. **Fase 1.** La exigencia se vuelve visible sobre todo a través de la fiscalización. Desde el
   26-02-2014 hay notas de sumarios, prohibiciones y cierres por ausencia del QF (29 en total), y la
   exigencia de presencia se menciona en 17 (la primera el 15-02-2014, un día después de la publicación).
   Titulares como "ISP revela que la falta más frecuente en farmacias es la ausencia de químicos
   farmacéuticos" (T13, 15 de julio de 2015). La frecuencia crece en el segundo semestre de 2015, con la
   apertura de farmacias comunales y las fiscalizaciones del ISP. Para la decisión de la admisión 2015
   (febrero de 2014 a enero de 2015) hubo 3 notas A y 8 C; para la admisión 2016, 14 A y 21 C. El mercado
   laboral del QF (B1) aparece recién en 2015: contrataciones en la red pública y en farmacias comunales,
   la denuncia del Colegio sobre condiciones en las cadenas ("por ley la mayoría de los locales de las
   cadenas debería tener, por lo menos, dos") y un sueldo de mercado citado por las farmacias
   independientes ("la renta bruta de un químico farmacéutico en el mercado es de dos millones de pesos",
   Cooperativa, 25-11-2015).
3. **En contra.** No hay notas que digan que las farmacias ya cumplían o que la exigencia no se
   aplicaría. Las cifras de fiscalización dicen lo contrario: 150 de 655 farmacias fiscalizadas en la
   Región Metropolitana quedaron con prohibición de funcionar por no contar con el QF (ISP, diciembre de
   2015).

### Límites

La búsqueda depende de que la dirección de la nota contenga "farmac" o "quimic" y de que el Internet
Archive la haya guardado; 145 notas del universo no tenían copia descargable. Los medios sin fecha en la
dirección (Cooperativa, 24horas, T13, Publimetro, Pulso, Qué Pasa) se buscaron por fecha de captura. No hay
prensa regional salvo la que publica BioBío. Una nota no dice quién la leyó.

### Farmacias municipales (agregado el 2026-09-20)

De las 128 notas clasificadas, **26 tratan de farmacias municipales o populares**, todas entre el 16 de
octubre de 2015 y el 27 de enero de 2016: cinco mencionan la exigencia de presencia del QF (A o A;C) y cuatro,
su contratación (B1). El resto son de cobertura general del fenómeno. La nota de Emol del 20-11-2015 ("Los
requisitos que deben cumplir los municipios para abrir una 'farmacia popular'") es la que enumera la
exigencia: la farmacia "debe funcionar siempre con un director técnico Químico Farmacéutico". Conteo de
aperturas del registro del ISP en el hallazgo 1am.
