# Flujos de n8n

Aquí van los flujos exportados de n8n en formato JSON.

Para exportar un flujo: en n8n, abrir el flujo → menú de tres puntos → **Download**. Guardar el archivo aquí con un nombre claro, por ejemplo `01_bot_principal.json`.

Antes de subirlo, revisar que el JSON no tenga tokens ni API keys. n8n guarda las credenciales aparte, pero conviene buscar en el archivo cualquier valor sensible escrito a mano en un nodo.

| Archivo | Qué hace |
| --- | --- |
| `01_bot_principal.json` | Bot de Telegram. El agente busca en Google Shopping con SerpAPI, compara y recomienda; responde dudas con RAG (`soporte_compra_clara`) y registra cada recomendación en Supabase (`registrar_consulta`) |
| `02_ingesta_faq.json` | Se ejecuta una vez. Carga las preguntas frecuentes en Supabase como embeddings de Gemini para el RAG. Si cambia `docs/faq_soporte.md`, hay que actualizar el nodo *Preguntas frecuentes* y volver a correrlo |

## Importar un flujo

En n8n: **Create Workflow** → menú de tres puntos → **Import from File** → elegir el JSON. Después abrir cada nodo con aviso rojo y seleccionar o crear su credencial.
