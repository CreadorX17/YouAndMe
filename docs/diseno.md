# Diseño

El diseño aprobado está en el mockup interactivo (privado de la autora):
https://claude.ai/artifact/T2pPoeEcn2ne5LPMSgpWE5

## Principios

- Claro y pastel, con morado suave por defecto (`#BDA8EE`). El color base es **personalizable** y mueve botones, estrellas y gráficas.
- Rellenos pastel con texto oscuro (contraste legible); el morado fuerte solo se usa en texto de acento.
- Iconos de trazo; sin emojis como iconos.
- Objetivos táctiles de al menos 48 px y soporte de texto grande.

## Estrella de puntos

Estrella de cinco puntas con trazo grueso redondeado, dibujada en vectores (`StarBadge`). No usa imágenes de terceros.

## Mascota

La ilustración de cada mascota **no** se personaliza dentro de la app: la dibujará la propia usuaria.
Las pantallas reservan un recuadro de imagen para cuando existan los dibujos.

## Adaptación

| Ancho | Navegación |
|---|---|
| < 840 px | Barra inferior |
| ≥ 840 px | Barra lateral (PC / tablet) |

## Comodidad de uso

- **Tamaño del texto:** además del ajuste del sistema, *Ajustes → Apariencia* permite elegir Normal, Grande o Muy grande (es de cada dispositivo).
- **Texto grande sin desbordes:** una prueba automática (`test/large_text_test.dart`) recorre todas las pantallas, las de entrada y las hojas de formulario en un móvil de 360 px con el texto a 1,5× y 2×. Las cuadrículas de celdas fijas (Más, Calendario) crecen o limitan el texto en lugar de recortarlo.
- **Botones al alcance del pulgar:** en las hojas, Guardar queda abajo a la derecha; si no caben dos botones en una fila pasan a columna. Eliminar va aparte, lejos de Guardar.
- **Deslizar entre pestañas** en el móvil (inicio, tareas, entrenar, más).
- **Fondo claro suave:** lavanda en lugar de blanco puro, que cansa la vista.
- **Selección sin depender del color:** el semáforo, los chips y el calendario de ánimo llevan además forma, número o icono, y avisan a los lectores de pantalla.
- **Equivocarse sale barato:** marcar una tarea, registrar un entrenamiento o canjear un premio muestran un aviso con **Deshacer**. Borrar algo pide confirmación, tanto con una pulsación larga como con el botón *Eliminar* de las hojas de edición.
- **Varias mascotas:** el Dom elige a cuál ve con un selector en la barra superior (solo aparece si hay más de una).
