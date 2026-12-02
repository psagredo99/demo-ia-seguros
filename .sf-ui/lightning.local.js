// Trampas de Lightning de este proyecto: lo que ha hecho fallar un locator
// razonable en esta org y cómo salvarlo. Lo leen y lo mantienen los agentes de
// sf-ui-skills (ver referencias/lightning.md del plugin). Se versiona.
//
// Cada trampa lleva una cabecera, que es de donde sale el índice
// (`grep -n '// ──' .sf-ui/lightning.local.js`), y 3-4 líneas:
//   // ── Título ──
//   // Síntoma: … Causa: … Qué hacer: …
// Si hace falta código, una función en el objeto de abajo, citada en la trampa
// como `ui.<nombre>`. El bloque de la sesión la recibe en `ui`.
// ── Vista de lista: la columna Número es rowheader ──
// Síntoma: getByRole("gridcell", { name: "AC-000125" }) no encuentra la fila. Causa: la primera columna
// (nombre o número del registro) es un rowheader con un link. Qué hacer: getByRole("rowheader", { name }) o
// getByRole("link", { name }).

// ── Fichas en caché tras desplegar layouts o FlexiPages ──
// Síntoma: tras desplegar un page layout, la ficha sigue mostrando el diseño anterior en la sesión abierta.
// Causa: Lightning guarda en caché la metadata de la ficha. Qué hacer: cerrar la sesión y abrirla de nuevo.

// ── Vista de lista: las cabeceras de columna salen como ocultas ──
// Síntoma: expect(getByRole("columnheader", { name: "Estado" })).toBeVisible() falla con «hidden» aunque la
// columna se ve. Causa: la tabla duplica la cabecera (una fija y otra oculta). Qué hacer: comprobar el texto de la
// primera fila: getByRole("grid").first().getByRole("row").first() → toContainText("Estado").

"use strict";

module.exports = {};
