# Criterio fijado antes de correr: la matrícula del técnico en farmacia frente a los otros técnicos de salud

**Estado:** aprobado por Diego el 2026-10-05, antes de correr. **Script:** 95. **Origen:** mapa de rivales,
fila "Auge del sector farmacia", parte (b) del bloque del técnico como termómetro del sector. Sigue a 1bq.

## Por qué

La matrícula de primer año de Técnico en Farmacia pasa de 153 en 2013 a 844 en 2019 (1bq, contexto). Un evaluador
puede leerlo como prueba de que todo el sector farmacéutico creció. La prueba pregunta si ese crecimiento es propio de
farmacia o si es parte de una ola de las carreras técnicas de salud. Si es una ola común, el número no dice nada sobre
las farmacias.

## Qué se miró antes de fijar esto

- La serie completa de Técnico en Farmacia (1bq): 82 en 2007, 49 en 2010, 153 en 2013, 844 en 2019.
- De las otras carreras técnicas, solo los nombres, el área y el mínimo anual de matrícula de primer año 2007-2019. **No
  se miró la serie de ninguna.** Hay 8 técnicos de salud con mínimo de al menos 50: Técnico en Enfermería, Técnico
  Dental y Asistente de Odontología, Técnico en Laboratorio Clínico, Técnico Laboratorista Dental, Técnico en
  Radiología y Radioterapia, Técnico en Podología, Técnico en Terapias Naturales y Naturopatía y Técnico en
  Masoterapia. En todas las áreas, 66 carreras técnicas cumplen ese mínimo.
- El ingreso del técnico en farmacia no acompaña al de QF después de la ley (1bq).

## Medida

Matrícula de primer año (MINEDUC, pregrado, nivel técnico de nivel superior, `anio_ing_carr_ori` igual al año), por
carrera genérica, en logaritmo. Tres niveles, cada uno el promedio del log de tres años:

- antes: 2007-2009 (centro en 2008); base: 2011-2013 (centro en 2012); después: 2017-2019 (centro en 2018).
- Ritmo previo = (base − antes) / 4; ritmo posterior = (después − base) / 6.
- **Aceleración** = ritmo posterior − ritmo previo. Descuenta la tendencia que cada carrera ya traía.

## Prueba primaria

Técnico en Farmacia frente a los 8 técnicos de salud con mínimo de al menos 50 (9 carreras en total). Se ordenan por
aceleración, de mayor a menor.

## Lectura, fijada antes

- **Técnico en Farmacia primera de 9** (p = 1/9 = 0,111, el mínimo posible con 9): **su crecimiento es propio de
  farmacia.** Es lo que predice un auge del sector, pero también un desborde de la demanda por QF: quienes quieren
  estudiar farmacia y no entran a QF, cuyo corte subió por demanda (1bp), pueden irse al técnico. Con el ingreso plano
  del técnico (1bq), no se lee como más demanda de trabajo. Se reporta como "propio de farmacia, sin separar auge de
  desborde".
- **Técnico en Farmacia no es primera:** **no se distingue de los técnicos de salud.** El ×5,5 es parte de una ola
  común y no aporta evidencia de un auge del sector farmacéutico.

## Secundarios, descriptivos

1. El mismo orden entre las 67 carreras técnicas de todas las áreas (las 66 con mínimo de al menos 50 más Técnico en
   Farmacia), con su rango y su percentil.
2. Solo el crecimiento posterior (después − base), sin descontar la tendencia, entre los 9 técnicos de salud.
3. Titulados (MINEDUC, mismos años y la misma aceleración), entre los 9 técnicos de salud.
4. Número de instituciones con matrícula de primer año (aperturas), con la misma aceleración, entre los 9.
5. Serie año a año de Técnico en Farmacia menos la mediana de los otros 8 técnicos de salud (log, 2013 = 0), para la
   figura.

## Límites, declarados antes

- **Con 9 carreras, la prueba no alcanza p ≤ 0,10.** Que quede primera es un orden, no una significancia.
- **No separa auge del sector de desborde de la demanda por QF.** Las dos predicen que el técnico en farmacia crece
  más que los otros técnicos de salud. Lo que las separa es el ingreso (1bq), no la cantidad.
- **Técnico en Farmacia es chica** (49 en 2010), así que su log se mueve mucho con pocos alumnos. Los promedios de tres
  años lo atenúan.
- **La matrícula técnica mide oferta de cursos y decisión de estudiar, no empleo en farmacias.**
