# Compra Clara

Asistente de compras con inteligencia artificial que busca productos en internet, los compara y recomienda la mejor opción. Está pensado sobre todo para adultos mayores, personas con discapacidad y familiares que compran por ellos, y se usa escribiendo en un chat de Telegram.

Proyecto final de **Administración de Empresas de Software**, grupo 7132, Facultad de Ciencias, UNAM. Semestre 2027-1.

## Objetivo

Que cualquier persona pueda pedir un producto en lenguaje natural y reciba una recomendación clara: dónde conviene comprarlo, el precio final con envío y qué tan confiable es el vendedor, sin tener que comparar página por página.

## Funcionalidades

| Funcionalidad | Estado |
| --- | --- |
| Bot de Telegram que recibe mensajes de texto | Listo |
| Notas de voz | Fuera del alcance de esta versión |
| Agente que pregunta lo que falta y recuerda la conversación (memoria por chat) | Listo |
| Agente que busca el producto en Google Shopping México (SerpAPI) | Listo |
| Agente que compara opciones y recomienda la mejor (precio, tienda, calificación) | Listo |
| Agente de soporte con RAG sobre preguntas frecuentes (Supabase + pgvector) | Listo |
| Registro de cada recomendación en Supabase, sin datos personales | Listo |

> Actualizar esta tabla conforme se termine cada funcionalidad. Solo se marca como lista lo que esté en el repositorio.

## Arquitectura

```
Usuario (Telegram) ──► n8n
                        ├─ Transcripción de voz
                        ├─ Agente de compras (LLM) ──► SerpAPI (Google Shopping)
                        ├─ Agente de soporte (RAG) ──► Supabase (pgvector)
                        └─ Registro de consultas  ──► Supabase (PostgreSQL)
```

## Tecnologías

| Herramienta | Uso | Costo |
| --- | --- | --- |
| n8n | Orquestación de los agentes y flujos | Gratuito (self-hosted) / prueba en la nube |
| Telegram Bot API | Interfaz de chat con el usuario | Gratuito |
| Gemini (Google AI Studio) | Modelo de lenguaje y embeddings | Capa gratuita |
| Supabase | PostgreSQL + pgvector para RAG y registro | Capa gratuita |
| SerpAPI (Google Shopping México) | Búsqueda de productos, precios y tiendas | Plan gratuito |
| GitHub | Control de versiones | Gratuito |

## Estructura del repositorio

```
.
├── workflows/     Flujos de n8n exportados en JSON (sin credenciales)
├── database/      Scripts SQL para crear la base de datos en Supabase
├── prompts/       Instrucciones de sistema de cada agente
├── docs/          Documentación, base de conocimiento del RAG y evidencias
└── .env.example   Variables de entorno necesarias (sin valores reales)
```

## Requisitos previos

- Docker (para correr n8n de forma local y gratuita)
- Bot de Telegram creado con [@BotFather](https://t.me/BotFather)
- Proyecto en [Supabase](https://supabase.com)
- API key de Google AI Studio (Gemini)
- API key de [SerpAPI](https://serpapi.com) (plan gratuito)

## Instalación y ejecución

1. Clonar el repositorio:
   ```bash
   git clone https://github.com/Tonagg/proyectoadmin.git
   cd proyectoadmin
   ```
2. Copiar las variables de entorno y llenarlas con valores propios:
   ```bash
   cp .env.example .env
   ```
3. Crear la base de datos: en Supabase, abrir **SQL Editor** y ejecutar `database/schema.sql`.
4. Cargar la base de conocimiento del agente de soporte: importar `workflows/02_ingesta_faq.json` en n8n y ejecutarlo una vez. Guarda `docs/faq_soporte.md` en la tabla `documents` como embeddings.
5. Levantar n8n con un túnel HTTPS (Telegram solo manda mensajes a webhooks con HTTPS). En una terminal:
   ```bash
   cloudflared tunnel --url http://localhost:5678
   ```
   Copiar la dirección `https://...trycloudflare.com` que imprime y, en otra terminal:
   ```bash
   docker volume create n8n_data
   docker run -d --name n8n -p 5678:5678 \
     -e WEBHOOK_URL=https://TU-DIRECCION.trycloudflare.com/ \
     -e N8N_PROXY_HOPS=1 \
     -v n8n_data:/home/node/.n8n \
     docker.n8n.io/n8nio/n8n
   ```
   y abrir `http://localhost:5678`. El túnel rápido cambia de dirección cada vez que se reinicia: si pasa, hay que volver a crear el contenedor con la dirección nueva y volver a publicar el flujo para que Telegram registre el webhook.
6. En n8n, importar los flujos de `workflows/` (**Import from File**) y configurar las credenciales de Telegram, Gemini, Supabase y SerpAPI.
7. Activar el flujo principal y escribirle al bot en Telegram.


## Equipo

| Integrante | Responsabilidades |
| --- | --- |
| Avila Barba Erick Yahir | Investigación, desarrollo, pruebas y documentación |
| Bello Valenzo Sergio Abelardo | Investigación, desarrollo, pruebas y documentación |
| Galvan Cordoba Uriel Federico | Investigación, desarrollo, pruebas y documentación |
| González Gutiérrez Antonio Tonatiuh | Investigación, desarrollo, pruebas y documentación |

## Documentación

El documento del proyecto, con plan, requerimientos, recursos y diagramas UML, está en [`docs/Documentacion_proyecto.pdf`](docs/Documentacion_proyecto.pdf). Los diagramas también se pueden ver directo en [`docs/`](docs/README.md).

## Evidencias

**Video demostrativo (3 min):** [`docs/video/Compra_Clara_demo.mp4`](docs/video/Compra_Clara_demo.mp4). Muestra el problema, una compra completa en Telegram, dos preguntas de soporte, el flujo de n8n y las tablas de Supabase.

Capturas del funcionamiento en [`docs/evidencias/`](docs/evidencias/):

| Recomendación | Soporte: datos | Soporte: pedido |
| --- | --- | --- |
| ![Recomendación](docs/evidencias/01_recomendacion.png) | ![Soporte datos](docs/evidencias/02_soporte_datos.png) | ![Soporte pedido](docs/evidencias/03_soporte_pedido.png) |

Ejecución exitosa en n8n:

![Ejecución n8n](docs/evidencias/04_ejecucion_n8n.png)

Tablas en Supabase (`consultas` guarda un hash del chat, no datos personales; `documents` tiene las preguntas frecuentes con sus embeddings):

![Supabase consultas](docs/evidencias/05_supabase_consultas.png)

![Supabase documents](docs/evidencias/06_supabase_documents.png)
