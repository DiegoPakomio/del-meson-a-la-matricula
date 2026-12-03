# Criterio: la búsqueda afinada sin la regla de ajuste, con el menú completo

Propuesto y aprobado por Diego el 2026-10-10 ("dale"). Responde a R1.2 del referato de la undécima corrida (`feedback/referato_simulado_2026-10-10.md`,
triage en `docs/decisiones.md` §1o). Script 132, hallazgo 1cx. Se sube aprobado y antes de correr.

## La rival

La regla de ajuste saca de la comparación a las carreras cuyo error de ajuste previo cae en el tercio peor. En el menú completo
(1cv), Obstetricia, Terapia Ocupacional, Kinesiología y Fonoaudiología quedan fuera en todas sus especificaciones (Figura 3),
y Terapia Ocupacional y Obstetricia son las de mayor crecimiento previo del pool. La sensibilidad sin la regla solo existe para
el menú anterior (1ct: Obstetricia iguala a QF y el p pasa a 2/18, 2/17, 2/50 y 2/46).

## La cuenta

El p afinado de los cuatro menús completos de 1cv (pool con tres y con cuatro eslabones; universo con tres y con cuatro), con
las mismas tablas de `data/processed/menu_afinado_completo.rds` y sin la regla de ajuste: todas las especificaciones cuentan,
cualquiera sea el ajuste previo. No se estima nada nuevo.

**Se informa:**
- el p afinado sin la regla;
- las carreras que igualan o superan a QF, con su mejor especificación;
- el lugar de su ajuste previo en cada eslabón de esa especificación.

**Guarda:** con la regla, el script reproduce los cuatro p de 1cv (1/18, 1/17, 1/50 y 1/46) y los mejores niveles de cada
carrera.

## Lectura fijada

La regla registrada sigue siendo la principal: es la inferencia del paper. VI reemplaza la oración sobre el menú anterior por
una con el resultado del menú completo:
- **Si sin la regla el p queda dentro de los umbrales de 1cn** (≤ 2/18 y ≤ 2/17 en el pool; ≤ 5/50 y a lo sumo el 10% de las
  carreras con el ingreso en el universo): VI dice quién iguala a QF sin la regla y que el p no sale de esos umbrales.
- **Si sale de ellos:** VI dice que con el menú completo el resultado depende de la regla de ajuste. Nombra las carreras que
  igualan o superan a QF y el lugar de su ajuste previo, y el resumen, I y VIII lo recuerdan con el dato.

El menú anterior y 1ct quedan en el apéndice como versión anterior.

## Lo que ya se sabe

- Se sabe el resultado de 1ct con el menú anterior, y que en el menú completo las cuatro carreras quedan fuera en todas sus
  especificaciones por la regla.
- No se conoce el nivel de ninguna carrera sin la regla con el menú completo.
