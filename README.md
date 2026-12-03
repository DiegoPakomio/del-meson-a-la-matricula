# Del mesón a la matrícula

**La transmisión de un mandato de dotación farmacéutica a la educación superior en Chile.** Diego Pakomio, Facultad de Economía y Negocios, Universidad de Chile.

> Versión preliminar, diciembre de 2026. Por favor no citar sin autorización del autor.

## La pregunta

La Ley 20.724 de 2014 agregó al Código Sanitario el Art. 129 A, que obliga a cada farmacia a tener un químico farmacéutico presente durante todo su horario de funcionamiento. Antes bastaban ocho horas. ¿Cambió esa exigencia la decisión de invertir en la carrera de Química y Farmacia?

El trabajo sigue la reforma como una cadena: la ley obliga a contratar químicos farmacéuticos con una oferta de profesionales fija en el corto plazo, la carrera pasa a pagar mejor que las demás, los postulantes la prefieren, las universidades abren programas y sube la matrícula.

## Resultado principal

Cada eslabón se mide año a año con diferencias en diferencias sintéticas, con 2007-2014 como período previo, frente a un grupo de carreras de comparación fijado de antemano y frente a cincuenta carreras del sistema de admisión.

- El ingreso relativo de los recién titulados de Química y Farmacia sube desde 2014.
- La fracción de postulantes que la pone en primer lugar sube desde la admisión 2015.
- Los programas y la matrícula de primer año saltan en 2018-2019, con la matrícula 42 % sobre su contrafactual.
- Es la única carrera de las cincuenta que queda entre las cinco primeras en los cuatro eslabones. La cadena no aparece con una ley ficticia ni en dos carreras sin el mandato que comparten postulantes con ella.

## Qué hay en el repositorio

| Qué | Dónde |
|---|---|
| Manuscrito y apéndice (texto fuente y PDF) | `papers/manuscrito.md`, `papers/apendice_en_linea.md` y sus PDF |
| Código de análisis, en orden de ejecución | `scripts/`, descritos uno por uno en `docs/scripts.md` |
| Figuras y tablas | `output/` |
| Criterios de cada análisis, fijados antes de correrlo | `docs/criterio_*.md`, `docs/preregistro_scm_matricula.md`, `docs/pool_control_hagemann_preespecificado.md` |
| Registro de resultados, con sus números y scripts | `docs/hallazgos.md` |
| Explicaciones alternativas consideradas en cada eslabón | `docs/mapa_rivales_cadena.md` |
| Análisis que se probaron y por qué no entran al paper | `avances_potenciales/README.md` |
| Contraste de las estimaciones principales con otro software (StatsPAI, en Python) | `replicacion_statspai/` |
| Fuentes de datos | `docs/data_sources.md` |
| Compilación del PDF y herramientas | `docs/build.md` |

Este repositorio es la versión pública del proyecto. Las notas internas de trabajo no se incluyen, por lo que algunos documentos mencionan archivos que no están aquí (por ejemplo, `docs/decisiones.md`).

## Cómo reproducirlo

1. Abrir `piso-demanda.Rproj` en RStudio, que activa `renv`, y correr `renv::restore()` para instalar las versiones exactas de los paquetes.
2. Descargar los datos crudos según `docs/data_sources.md`. Provienen del DEMRE, el Mineduc, el SIES, el CNED, la Superintendencia de Salud, el ISP y el SII.
3. Correr los scripts de `scripts/` en orden numérico. Los comandos para compilar el manuscrito están en `docs/build.md`.

## Datos y privacidad

Los datos crudos no se publican: algunos traen datos personales o identificadores anónimos, y otros se obtuvieron por solicitud de acceso a la información pública. Los archivos procesados que sí están en el repositorio contienen solo conteos agregados.

## Contacto

Diego Pakomio, dpakomio@fen.uchile.cl.
