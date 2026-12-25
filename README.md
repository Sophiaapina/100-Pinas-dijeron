# 🍍 100 Piñas Dijeron

**100 Piñas Dijeron** es un juego web multijugador inspirado en los concursos de respuestas populares. Dos equipos compiten por revelar las respuestas de un tablero, acumular puntos y ganar rondas. La experiencia está pensada para jugarse en familia o con amigos: una persona administra el concurso, los participantes juegan desde sus teléfonos y una pantalla grande muestra el espectáculo en tiempo real.

> Proyecto desarrollado con React, TypeScript, Vite y Supabase. La aplicación se publica como sitio estático en GitHub Pages y utiliza Supabase para autenticación anónima, base de datos y sincronización en vivo.

---

## 🎮 ¿Cómo se juega?

La partida se desarrolla con tres pantallas que trabajan juntas:

| Pantalla | Quién la utiliza | Para qué sirve |
| --- | --- | --- |
| **Administración** | Presentador / anfitrión | Crea la sala, organiza equipos, controla las rondas, administra preguntas y valida respuestas. |
| **Capitanes** | Dos personas, una por equipo | Escanean el mismo QR, registran el nombre de su equipo, su propio nombre y la lista de integrantes. Solo ellos usan el botón del duelo. |
| **TV / Tablero** | Todos los jugadores | Muestra el QR de acceso, reglas, capitanes, pregunta, respuestas, marcador, efectos y resultado final. |

### Flujo de una partida

1. El presentador crea una sala y comparte el QR con dos personas: una será capitana de cada equipo.
2. Cada capitán escanea el QR, elige el equipo, escribe el nombre del equipo, su propio nombre y agrega a todos sus integrantes. El capitán se incluye automáticamente.
3. Los familiares no necesitan escanear el QR ni usar sus teléfonos; los dos capitanes registran a sus equipos completos.
4. El presentador revisa los dos equipos y comienza la partida cuando ambos están completos.
5. El presentador selecciona una pregunta del banco. En cada pregunta se abre automáticamente el duelo entre los dos capitanes.
6. El primer capitán que pulsa gana el duelo y la pantalla muestra su nombre y equipo. El presentador decide qué equipo comienza.
7. Durante el tablero, el presentador valida las respuestas. Las respuestas correctas se revelan y suman puntos; los errores se registran como strikes.
8. Cuando se habilita el robo, el presentador administra la oportunidad de robo desde su panel.
9. El presentador controla el cierre de la ronda y el avance a la siguiente.
10. Al finalizar la partida, la pantalla de TV puede mostrar la presentación final con marcador, equipo ganador, premios individuales, podio y créditos.
10. Al finalizar la partida, la pantalla de TV puede mostrar la presentación final con marcador, equipo ganador, premios individuales, podio y créditos.

El presentador conserva el control de la partida: puede administrar preguntas, validar respuestas, ajustar el marcador y manejar las pantallas de TV desde el panel.

---

## ✨ Funciones principales

### Panel de administración
- Crear salas y compartir el código de acceso.
- Consultar los dos equipos registrados y sus integrantes.
- Cambiar nombres de equipos y mover integrantes (los capitanes permanecen asignados a su equipo).
- Definir el número de rondas.
- Iniciar la partida y controlar el flujo del concurso.
- Seleccionar preguntas y validar respuestas correctas o incorrectas.
- Consultar y ajustar las puntuaciones.
- Administrar el banco de preguntas: crear, editar, activar, desactivar y eliminar.
- Importar y exportar preguntas mediante archivos CSV.
- Controlar de forma independiente lo que aparece en la pantalla de TV.
- Disparar efectos de sonido desde la cabina del presentador.

### Experiencia de los participantes
- Acceso desde el navegador del teléfono mediante código o QR.
- Entrada con nombre y autenticación anónima; no se requiere crear una cuenta tradicional.
- Foto de perfil opcional (selfie).
- Marcador y puntos de la ronda sincronizados.
- Un botón de duelo exclusivo para los dos capitanes, disponible al inicio de cada pregunta.
- Reacciones de audiencia para animar el concurso.
- Efectos de sonido y vibración compatibles con el dispositivo.

### Pantalla de TV
- Sala de espera con QR y reglas.
- Presentación de los capitanes y de las preguntas.
- Duelo, tablero de respuestas, puntos y strikes.
- Avisos visuales y sonoros de las distintas fases.
- Pantalla de resultado de ronda y cierre de partida.
- Modo de pantalla completa.
- Presentación final animada con marcador, ganadores, premios, podio y créditos.

---

## 🧰 Tecnologías

- **React 18** y **TypeScript** — interfaz y lógica de la aplicación.
- **Vite 5** — desarrollo y compilación.
- **Supabase** — PostgreSQL, autenticación anónima, funciones RPC, políticas de acceso y sincronización de datos.
- **qrcode.react** — generación del QR para entrar a la sala.
- **GitHub Actions + GitHub Pages** — compilación y publicación automática.

---

## 📁 Estructura del proyecto

```text
.
├── .github/
│   └── workflows/
│       └── static.yml       # Compilación y despliegue en GitHub Pages
├── public/                  # Archivos estáticos
├── src/
│   ├── App.tsx              # Panel admin, experiencia móvil y pantalla TV
│   ├── FinalShow.tsx        # Presentación animada de resultados y premios
│   ├── audio.ts             # Efectos de sonido del concurso
│   ├── awards.ts            # Cálculo de premios y estadísticas
│   ├── main.tsx             # Inicialización y selección de pantalla
│   ├── supa.ts              # Cliente Supabase y carga/sincronización del juego
│   └── theme.css            # Estilos globales
├── supabase/
│   ├── 1_schema.sql
│   ├── 2_reglas.sql
│   ├── 3_capitanes_y_rondas.sql
│   ├── 4_premios.sql
│   ├── 5_control_pantallas_votacion.sql
│   ├── 6_capitanes_aleatorios_final_ruido.sql
│   ├── 7_tv_show_2_0.sql
│   ├── 8_audio_show_control.sql
│   ├── 9_player_selfie_avatars.sql
│   ├── 10_reactions_noise_fix.sql
│   ├── 11_flujo_definitivo_concurso.sql
│   ├── 12_control_pantallas_tv_admin.sql
│   └── 13_reacciones_con_nombre.sql
├── index.html
├── package.json
├── package-lock.json
└── vite.config.ts
```

---

## 🚀 Ejecutar el proyecto localmente

### Requisitos
- Node.js 20 o superior (el despliegue utiliza Node.js 24).
- npm.
- Un proyecto de Supabase.

### 1. Clonar e instalar

```bash
git clone https://github.com/Sophiaapina/Loteria.git
cd Loteria
npm ci
```

### 2. Configurar Supabase

En el panel de Supabase:

1. Crea o selecciona el proyecto que utilizará el juego.
2. En **Authentication → Sign In / Providers**, habilita **Anonymous sign-ins**.
3. Abre **SQL Editor** y ejecuta las migraciones de la carpeta `supabase/` en el orden indicado en la siguiente sección.
4. En **Project Settings → API** copia la **Project URL** y la clave pública **anon** (o publishable key, si tu configuración la utiliza).

### 3. Aplicar las migraciones SQL

Para una base de datos nueva, ejecuta una sola vez los archivos en este orden:

1. `supabase/1_schema.sql`
2. `supabase/2_reglas.sql`
3. `supabase/3_capitanes_y_rondas.sql`
4. `supabase/4_premios.sql`
5. `supabase/5_control_pantallas_votacion.sql`
6. `supabase/6_capitanes_aleatorios_final_ruido.sql`
7. `supabase/7_tv_show_2_0.sql`
8. `supabase/8_audio_show_control.sql`
9. `supabase/9_player_selfie_avatars.sql`
10. `supabase/10_reactions_noise_fix.sql`
11. `supabase/11_flujo_definitivo_concurso.sql`
12. `supabase/12_control_pantallas_tv_admin.sql`
13. `supabase/13_reacciones_con_nombre.sql`
14. `supabase/14_capitanes_registro_equipo.sql`

**Importante:** si la base de datos ya tiene migraciones aplicadas, no vuelvas a ejecutar todo a ciegas. Aplica únicamente las migraciones que todavía falten y conserva los datos existentes. Las migraciones se ejecutan desde Supabase → **SQL Editor**.

### 4. Crear el archivo de entorno

Crea un archivo llamado `.env` en la raíz del proyecto:

```env
VITE_SUPABASE_URL=https://TU-PROYECTO.supabase.co
VITE_SUPABASE_ANON_KEY=TU_CLAVE_PUBLICA_ANON
```

Sustituye los valores de ejemplo por los de tu proyecto. No escribas aquí una clave `service_role` ni publiques secretos. El archivo `.env` no debe subirse al repositorio.

### 5. Iniciar el servidor

```bash
npm run dev
```

Vite mostrará en la terminal la dirección local, normalmente:

```text
http://localhost:5173/
```

Para generar la versión de producción:

```bash
npm run build
```

Los archivos compilados se generan en `dist/`.

---

## 🔗 Rutas de la aplicación

Las tres pantallas forman parte del mismo sitio. El código de sala se pasa mediante el parámetro `c`.

| Pantalla | Ruta | Ejemplo |
| --- | --- | --- |
| Administración | `/` | `/?c=123456` |
| Jugadores | `/play` | `/play?c=123456` |
| TV / tablero | `/board` | `/board?c=123456` |

La pantalla de administración crea una partida nueva. Después de crearla, comparte el enlace de jugadores y abre el enlace de TV para proyectarlo en una pantalla grande.

En el entorno publicado, las rutas incluyen el prefijo del repositorio:

- Administración: [https://sophiaapina.github.io/Loteria/](https://sophiaapina.github.io/Loteria/)
- Jugadores: [https://sophiaapina.github.io/Loteria/play](https://sophiaapina.github.io/Loteria/play)
- TV / tablero: [https://sophiaapina.github.io/Loteria/board](https://sophiaapina.github.io/Loteria/board)

Añade `?c=CODIGO` al final del enlace para entrar a una sala concreta.

---

## 🌐 Despliegue en GitHub Pages

El proyecto ya incluye el workflow `.github/workflows/static.yml`. Cada actualización enviada a la rama `main` ejecuta automáticamente:

1. Descarga el repositorio.
2. Instala dependencias con `npm ci`.
3. Compila con `npm run build`.
4. Prepara `404.html` para permitir la navegación directa a las rutas internas.
5. Publica la carpeta `dist/` en GitHub Pages.

### Configuración necesaria en GitHub

En el repositorio, abre **Settings → Secrets and variables → Actions** y registra estos *Repository secrets*:

| Nombre | Valor |
| --- | --- |
| `VITE_SUPABASE_URL` | URL del proyecto Supabase |
| `VITE_SUPABASE_ANON_KEY` | Clave pública anon del proyecto Supabase |

Después, en **Settings → Pages**, selecciona **GitHub Actions** como fuente de publicación.

El workflow se ejecuta al hacer push a `main`; también puede iniciarse manualmente desde la pestaña **Actions**.

---

## 🔐 Seguridad y configuración

- La aplicación utiliza autenticación anónima de Supabase para identificar las sesiones de los dos capitanes. Los integrantes registrados desde esos teléfonos son nombres dentro de los equipos y no necesitan sesión propia.
- Las operaciones de administración se validan en la base de datos mediante las funciones y políticas definidas en SQL.
- La clave anon es una clave pública de cliente: la protección de los datos depende de las políticas RLS y las funciones SQL del proyecto.
- Nunca incluyas una clave `service_role`, contraseñas ni otros secretos en el código del navegador, en `.env.example` o en GitHub.
- Para desarrollo local, utiliza tu propio archivo `.env`; para GitHub Actions, utiliza los *Repository secrets* indicados arriba.

---

## 🧑‍💻 Desarrollo y mantenimiento

- La lógica de las pantallas se encuentra principalmente en `src/App.tsx`.
- La sincronización y las consultas a Supabase están centralizadas en `src/supa.ts`.
- Los efectos de sonido se gestionan en `src/audio.ts`.
- El cálculo de premios y estadísticas se encuentra en `src/awards.ts`.
- La secuencia de presentación final está en `src/FinalShow.tsx`.
- Los cambios de estructura y funciones de base de datos deben documentarse como nuevas migraciones SQL dentro de `supabase/`. Evita modificar migraciones que ya se hayan ejecutado en una base de datos en uso.

### Comandos disponibles

| Comando | Descripción |
| --- | --- |
| `npm ci` | Instala las dependencias usando el lockfile. |
| `npm run dev` | Inicia el servidor local de desarrollo. |
| `npm run build` | Compila la aplicación para producción. |

---

## 📄 Licencia

Este repositorio no especifica una licencia de código abierto. Si deseas reutilizar, modificar o distribuir el proyecto, consulta primero con la persona propietaria del repositorio.

---

**🍍 100 Piñas Dijeron — ¡Que comience el concurso!**
