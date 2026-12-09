# Flujos de n8n

Aquí van los flujos exportados de n8n en formato JSON.

Para exportar un flujo: en n8n, abrir el flujo → menú de tres puntos → **Download**. Guardar el archivo aquí con un nombre claro, por ejemplo `01_bot_principal.json`.

Antes de subirlo, revisar que el JSON no tenga tokens ni API keys. n8n guarda las credenciales aparte, pero conviene buscar en el archivo cualquier valor sensible escrito a mano en un nodo.

| Archivo | Qué hace |
| --- | --- |
| `01_bot_principal.json` | Recibe mensajes de Telegram, el agente busca en Google Shopping con SerpAPI, compara y responde la mejor opción |
| `02_ingesta_faq.json` | Carga `docs/faq_soporte.md` en Supabase como embeddings para el RAG |

## Importar un flujo

En n8n: **Create Workflow** → menú de tres puntos → **Import from File** → elegir el JSON. Después abrir cada nodo con aviso rojo y seleccionar o crear su credencial.
