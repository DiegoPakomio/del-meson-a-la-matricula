# Pool de control pre-especificado — test de Hagemann (2025) para matrícula

**Fecha de fijación ex ante:** 2026-08-15
**Método objetivo:** test de rearrangement de Hagemann (2025, *Review of Economic
Studies*) para inferencia con un único cluster tratado y un número fijo de
clusters heterogéneos. QF es la única carrera tratada; el resto, controles.
**Outcome:** matrícula de primer año (`anio_ing_carr_ori == cat_periodo`),
ventana causal 2007-2019, base log-promedio 2010-2013.

> **INTEGRIDAD (registro de provenance).** Este pool y su regla de inclusión se
> fijaron ANTES de correr el test y ANTES de ver dónde cae QF. La única perilla
> de sensibilidad admitida es ϱ. No se agrega ni quita ninguna carrera en función
> del resultado. Si el test no rechaza —o solo rechaza a ϱ cercano a 1— se
> reporta tal cual. Este documento es la evidencia de la pre-especificación.

---

## A. Registro ex-ante

### A.1 Origen del pool
Fijado en la instrucción de la tarea (sesión 2026-08-15). Motivación por tiers:

- **5 controles originales** (comparabilidad con el proyecto previo): Derecho,
  Ing. Comercial, Ing. Civil Industrial, Medicina, Odontología.
- **Tier A** (salud/ciencia licenciada, oferta elástica, espejo del canal
  extensivo de QF): Enfermería, Kinesiología, Nutrición y Dietética, Tecnología
  Médica, Fonoaudiología, Terapia Ocupacional, Medicina Veterinaria, Obstetricia
  y Puericultura.
- **Tier B** (profesionales de oferta elástica que amplían el universo de
  referencia): Psicología, Contador Auditor, Arquitectura, Ing. en Construcción.
- **Ampliación opcional a q=20** (solo si hace falta): Trabajo Social, Ing. en
  Alimentos.

**q alcanzado:** pool base = 18 clusters (17 controles + QF); con la ampliación
= 20 clusters (19 controles + QF). La convención exacta de q se confirma contra
el paquete oficial al implementar.

### A.2 Exclusiones motivadas (documentadas ex ante)
- **Pedagogías:** shock propio (Carrera Docente 2016 + nuevos requisitos de
  admisión) → violaría tendencias paralelas.
- **Bioquímica y Química:** sustitutos cercanos de QF → riesgo de SUTVA (si la
  regulación desvió estudiantes hacia QF desde ahí, inflarían el efecto medido).
- **Carreras muy pequeñas o de serie discontinua:** rompen la normalidad
  aproximada de los estimadores por cluster que el test asume.

### A.3 Regla de inclusión de glosas
Los datos MINEDUC nombran una misma carrera con múltiples glosas entre
universidades y años. Regla:

**INCLUIR** por carrera: la glosa base + los sinónimos de la MISMA carrera
profesional (cola `…, LICENCIATURA EN …`; nombres alternativos que universidades
usan de forma persistente para el mismo título).

**EXCLUIR** siempre: prosecución / continuidad / plan especial / PCE / PET /
executive / advance / vespertino / "para profesionales o técnicos" (poblaciones
distintas: titulación de personas ya trabajando, no matrícula de primer año
estándar), y glosas que pertenecen a otra carrera.

Filtros base idénticos a QF (script 02): `nivel_global == "Pregrado"`;
`nivel_carrera_1 ∈ {"Profesional Con Licenciatura","Profesional Sin
Licenciatura"}`; `anio_ing_carr_ori == cat_periodo`.

### A.4 Mapeo de glosas confirmado (carreras limpias)
| Carrera | Glosas incluidas |
|---|---|
| QF (tratada) | `QUIMICA Y FARMACIA` + cola `…LICENCIATURA EN FARMACIA` |
| Medicina | `MEDICINA` + cola `…LICENCIATURA EN MEDICINA` |
| Odontología | `ODONTOLOGIA` + cola |
| Derecho | `DERECHO` + cola `…CIENCIAS JURIDICAS Y SOCIALES` (+ `…BACH`) |
| Ing. Comercial | `INGENIERIA COMERCIAL` + cola `…CIENCIAS ECONOMICAS` |
| Ing. Civil Industrial | `INGENIERIA CIVIL INDUSTRIAL` + cola (excluye menciones) |
| Fonoaudiología | `FONOAUDIOLOGIA` + cola |
| Terapia Ocupacional | `TERAPIA OCUPACIONAL` + cola |
| Medicina Veterinaria | `MEDICINA VETERINARIA` + cola |
| Arquitectura | `ARQUITECTURA` + cola (excluye DEL PAISAJE, diseño interiores) |
| Psicología | `PSICOLOGIA` + colas `…/LICENCIATURA` (excluye executive/advance/online) |

### A.5 Mapeo con decisión pendiente
Ver Sección B. Afecta: D0 (cola LICENCIATURA de los 5 originales), D5 (Tec.
Médica por-mención), D6 (Contador Auditor fragmentado), D9 (Ing. Alimentos
chica). Decisiones operativas menores (D1 Enfermería, D2 Kinesiología, D3
Obstetricia, D4 Nutrición, D7 Construcción, D8 Trabajo Social) se cierran en
Claude Code.

### A.6 Hallazgo de medición destapado por el scan (relevante para D0)
El bug de glosa ya corregido para QF (U. de Chile: `…, LICENCIATURA EN FARMACIA`
hasta 2013 → `QUIMICA Y FARMACIA` desde 2014) **no es exclusivo de QF**. La misma
"cola LICENCIATURA", presente solo hasta 2013 y ausente después, existe en las 5
carreras control originales y fue **excluida silenciosamente** por el *exact
match* del script 02:

| Carrera | Cola (solo pre-2014) | Total | Años |
|---|---|---|---|
| Medicina | `MEDICINA, LICENCIATURA EN MEDICINA` | 1.471 | 2007-2013 |
| Derecho | `DERECHO, LICENCIATURA EN CIENCIAS JURIDICAS Y SOCIALES` | 2.022 | 2009-2013 |
| Odontología | `ODONTOLOGIA, LICENCIATURA EN ODONTOLOGIA` | 778 | 2007-2013 |
| Ing. Comercial | `INGENIERIA COMERCIAL, LICENCIATURA EN CIENCIAS ECONOMICAS` | 2.395 | 2007-2013 |
| Ing. Civil Industrial | `…, LICENCIATURA EN CIENCIAS DE LA INGENIERIA` | 344 | 2010-2012 |

QF folded-in su cola; los controles no. Efecto: un escalón a la baja de ~5-11%
en la serie de cada control **justo en el borde del tratamiento (2013→2014)** —
el mismo patrón de confusor que se corrigió para QF, sin corregir en controles.
Las colas son modestas, pero la asimetría es real y toca la identificación.

---

## B. Decisiones de validez para el chat de diseño

> Contexto para el chat (sin acceso a disco): estamos por correr el test de
> Hagemann (2025) para el efecto de la Ley 20.724 sobre matrícula de QF, con QF
> como único tratado y ~17-19 carreras control. El test requiere que cada cluster
> sea una serie consistentemente definida y de varianza acotada (normalidad
> aproximada del estimador por cluster). El pool ya está pre-especificado; lo que
> sigue son decisiones de MEDICIÓN, no de composición del pool.

**D0 — Asimetría de la "cola LICENCIATURA".** Descubrimos que el pipeline actual
folded-in la cola pre-2013 de QF pero NO la de los 5 controles originales
(Medicina, Derecho, Odontología, Ing. Comercial, Ing. Civil Industrial), creando
en cada control un escalón a la baja de ~5-11% justo en 2013→2014 (ver A.6).
Pregunta de identificación: ¿(a) foldear la cola en TODAS las carreras
—consistente, pero altera el event-study de 5 controles ya reportado—, o (b)
dejar los 5 originales como están para la robustez "comparabilidad primero" y
aplicar la regla consistente solo al pool ampliado, cuantificando aparte si el
fold-in mueve algo en los 5? ¿Importa para el sesgo del contrafactual que el
escalón caiga exactamente en el año base?

**D5 — Definición de Tecnología Médica.** Algunas universidades admiten a
"Tecnología Médica" general y la mención se elige después; otras admiten
directamente por mención (imagenología, oftalmología, laboratorio clínico).
¿La unidad de medida correcta es la carrera-paraguas (subcontando universidades
que admiten segmentado) o el agregado de todas las menciones (definición más
completa pero más heterogénea)? ¿Riesgo para la comparabilidad como control?

**D6 — Contador Auditor como cluster.** Su matrícula está repartida en ~8 glosas
vivas equivalentes (`CONTADOR AUDITOR`, `AUDITORIA`, `CONTADOR PUBLICO Y
AUDITOR`, etc.). Aun agregándolas, la fragmentación sugiere heterogeneidad de
programas. ¿Conviene incluirla (amplía el universo de referencia) o dropearla
por ser un cluster ruidoso que degrada la normalidad aproximada exigida por el
test? Trade-off: q (poder) vs. limpieza de clusters.

**D9 — Ing. en Alimentos (solo si vamos a q=20).** Es chica (~150-200
matrículas/año) frente al resto. Nuestro propio criterio ex ante excluye
"carreras muy pequeñas" por normalidad por cluster. ¿Vale la pena sumarla para
acercarse a q=20 (umbral α=0.01 de Hagemann) aun a costa de meter un cluster de
cola pesada, o es preferible quedarse en q=17-19 con clusters más sanos?
