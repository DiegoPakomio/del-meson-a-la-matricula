# Criterio: la inferencia afinada sin la regla de ajuste

**Estado:** aprobado por Diego el 2026-10-08 ("dale"), antes de correr. **Script:** 128. **Hallazgo:** 1ct. **Origen:**
referato simulado de la novena corrida (`feedback/referato_simulado_2026-10-08.md`), R1.2; triage en `docs/decisiones.md`
§1k.

**Versión anterior de este criterio.** La propuesta del mismo día tenía cuatro partes (c47976b): el estimador de programas y
matrícula dentro del menú afinado (R1.1), la regla de ajuste (R1.2), la interferencia con los donantes de salud (R1.3) y un
shock de 2018 en las universidades que abrieron QF (prueba de R2.1). Diego decidió correr solo la regla de ajuste, y solo
sin regla. Las demás se responden con texto:
- **R1.1 no se corre.** Meter al menú el control sintético con intercepto les da a Terapia Ocupacional y Obstetricia, las
  dos carreras con mayor crecimiento previo del pool, un estimador que convierte esa expansión propia en efecto; la prueba
  podría fallar por eso y no por algo de QF. El SDID de la matrícula es el de la versión registrada antes de estimar, y el
  control sintético con intercepto ya se informa en VI como sensibilidad que falla.
- **R1.3 no se corre.** La participación de QF en las primeras preferencias del sistema sube 0,69 puntos entre 2013 y 2019,
  poco frente a lo que reciben las carreras de salud del pool.
- **R2.1 se responde con el Cuadro A3.** En las seis universidades que abren QF en 2014-2019, las demás carreras del pool
  abren entre cero y tres programas, frente a ocho de QF; casi la mitad del salto de Bioquímica de 2018 viene de la Universidad
  de Talca, estatal.

**Por qué pasa el filtro de alcance** (`docs/decisiones.md` §14). Enfrenta la inferencia de la cadena con una objeción que
la Figura A4 deja a la vista: la cadena más fuerte de Obstetricia en el pool con el ingreso queda primera en los cuatro
eslabones, con el ajuste previo en el tercio peor en tres, y la regla de ajuste es lo que la descarta.

## Qué se calcula

No se estima nada. Con las tablas que guardaron los scripts 119, 121, 123 y 124, se recalcula el p afinado de los cuatro
menús que informa el paper, una vez con la regla registrada (guarda) y otra sin regla de ajuste:

| Menú | Carreras | Especificaciones | Origen |
|---|---|---|---|
| Pool, tres eslabones | 18 | 315 | 1cp |
| Pool, con el ingreso (cuatro medidas) | 17 | 1.260 | 1cr |
| Universo, tres eslabones | 50 | 315 | 1cp |
| Universo, con el ingreso (dos medidas) | 46 | 630 | 1cs |

**Estadístico.** El de 1cn: el nivel de la cadena de una carrera en una especificación es su peor lugar dividido por el
número de carreras del eslabón. Con la regla registrada, si el ajuste previo de algún eslabón cae en el tercio peor, el
nivel es 1; sin regla, ese eslabón cuenta igual. Cada carrera se queda con su mejor nivel; el p afinado es la fracción de
carreras cuyo mejor nivel iguala o mejora el de QF, con los empates en contra.

**Lectura.** Descriptiva: la regla registrada sigue siendo la principal, porque un efecto grande sobre un contrafactual que
no reproduce el pasado no es evidencia. Se informa el p sin regla en cada menú y qué carreras igualan o superan a QF, con su
especificación y el lugar de su ajuste previo en cada eslabón.

## Lo que se sabe antes de correr

- Con la regla registrada: 1/18, 1/17, 1/50 y 1/46 (1cp, 1cr, 1cs).
- En el pool con el ingreso, la cadena más fuerte de Obstetricia queda primera en los cuatro eslabones (script 127), así
  que sin regla su nivel es 1/17, el mismo de QF, y el p es al menos 2/17. No se sabe si otra carrera también empata.

## Guardas

- Con la regla registrada, el script reproduce los cuatro p afinados de arriba y los mejores niveles guardados de cada
  carrera (scripts 121, 123 y 124).

## Qué cambia en el manuscrito (fijado ahora)

Una oración en el párrafo de la búsqueda de especificación de VI con el p sin regla del pool con el ingreso (el del Cuadro
1) y las carreras que empatan, y la razón de la regla: su ajuste falla por su propia trayectoria previa, y QF la pasa porque
venía plana. Si en algún otro menú el p sin regla cambia, se agrega en la misma oración. El Cuadro 1 no cambia.
