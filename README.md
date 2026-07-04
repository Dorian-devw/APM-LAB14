# CineKeep - Gestor de Películas Local (SQLite) 🎬

Este proyecto es una aplicación móvil desarrollada en **Flutter** para el **Laboratorio 14 (Gestión de Datos Locales)**. Permite gestionar una watchlist personal de películas (películas por ver y ya vistas) utilizando una base de datos local **SQLite** de forma eficiente y persistente.

La interfaz de usuario ha sido rediseñada para ofrecer una experiencia premium con un tema oscuro elegante, selector interactivo de estrellas para calificaciones y estadísticas integradas.

---

## 📋 Características Principales

* **Base de Datos Local (SQLite)**: Almacenamiento persistente de películas usando el paquete oficial `sqflite`.
* **Dashboard Estadístico**: Métricas en tiempo real en la cabecera mostrando el número total de películas, pendientes ("Por Ver") y completadas ("Vistas").
* **Buscador Dinámico**: Filtrado en tiempo real por título de película, director u opinión personal.
* **Filtros Rápidos**: Pestañas selectoras para alternar al instante entre ver "Todas", "Por Ver" o "Vistas".
* **Calificación por Estrellas**: Selector táctil e interactivo de 1 a 5 estrellas para valorar películas.
* **Operaciones CRUD Completas**:
  * **Crear**: Agregar nuevas películas con título, director, año, calificación, reseña y enlace de póster.
  * **Leer**: Visualización en tarjetas detalladas con pósters de películas (cargados dinámicamente desde URL).
  * **Actualizar**: Edición completa de la información o actualización rápida del estado ("Por ver" / "Vista") con un solo toque.
  * **Eliminar**: Eliminación permanente con diálogo de confirmación interactivo.

---

## 🖼️ Capturas de Pantalla y Flujo de la Aplicación

A continuación se detallan las interfaces de la aplicación CineKeep (SQLite) utilizando las capturas correspondientes ubicadas en la carpeta `public/`:

### 1. Pantalla Principal (Home con Película Agregada)

Muestra el listado de películas registradas en la base de datos SQLite local, las métricas del dashboard superior ("Total Películas", "Por Ver", "Vistas") y las opciones de filtrado rápido.
![Vista Home con Películas](public/LAB14-VistaPeliculaAgregadaHome.jpeg)

---

### 2. Agregar Nueva Película

El formulario interactivo para registrar una nueva película en la base de datos local.
![Agregar Película](public/LAB14-VistaAgregarNuevaPelicula.jpeg)

---

### 3. Validación y Vista Previa de Póster

El formulario incluye validaciones de campos obligatorios y permite previsualizar el póster a partir de la URL proporcionada.
![Vista Previa Póster](public/LAB14-VistaAgregarValidacionImagenPoster.jpeg)

---

### 4. Ingreso Manual de Datos

Llenado manual del formulario detallado con título, director, año, reseña, URL del póster y calificación antes de guardarse.
![Datos Manuales](public/LAB14-VistaPeliculaColocadaDatosManualmente.jpeg)

---

### 5. Búsqueda y Filtrado Dinámico

El buscador local permite filtrar instantáneamente las películas almacenadas en SQLite ingresando palabras clave del título, director o la crítica personal.
![Filtro de Búsqueda](public/LAB14-VistaFiltroPorOpinionEjemplo.jpeg)

---

### 6. Opción de Edición

Acceso a las opciones de edición de datos de una película existente a través del menú emergente en la tarjeta.
![Editar Película](public/LAB14-VistaAbrirOpcionEditar.jpeg)

---

### 7. Diálogo de Eliminación

Confirmación de eliminación segura interactiva para evitar pérdidas accidentales en la base de datos local.
![Eliminar Película](public/Lab14-VistaEliminarPelicula.jpeg)

---

## 🛠️ Requisitos del Sistema

Antes de iniciar la instalación y ejecución, asegúrate de contar con lo siguiente:

1. **Flutter SDK**: Versión `3.11.4` o superior estable instalada y configurada en tus variables de entorno.
2. **Dart SDK**: Integrado con la versión de Flutter.
3. **Dispositivo de Pruebas**:
   * Un emulador de Android (configurado a través de Android Studio) o simulador de iOS.
   * Un dispositivo físico Android/iOS conectado mediante cable USB con la **Depuración por USB** habilitada.
4. **Editor de Código**: VS Code, Android Studio o cualquier IDE con soporte para Flutter.

---

## 📦 Instalación y Configuración

Sigue estos pasos detallados para instalar el proyecto localmente:

### 1. Clonar o acceder al directorio del proyecto

Abre tu terminal y navega a la carpeta correspondiente al laboratorio:

```bash
cd c:\Users\ACER\Desktop\apm-lab16-sqlite
```

### 2. Descargar las dependencias de Flutter

Ejecuta el siguiente comando para descargar los paquetes configurados (tales como `sqflite` y `path`):

```bash
flutter pub get
```

### 3. Verificar dispositivos conectados

Asegúrate de que tu computadora reconozca tu celular o emulador:

```bash
flutter devices
```

---

## ▶️ Ejecución del Proyecto

Para iniciar la aplicación en tu dispositivo móvil o emulador:

```bash
flutter run
```

*Si tienes múltiples dispositivos conectados, puedes especificar el dispositivo deseado usando el ID obtenido en el paso anterior:*

```bash
flutter run -d <ID_DEL_DISPOSITIVO>
```

---

## 📂 Estructura del Código Fuente

El código se organiza bajo la arquitectura recomendada para aplicaciones Flutter:

* **[lib/models/movie.dart](file:///c:/Users/ACER/Desktop/apm-lab16-sqlite/lib/models/movie.dart)**: Define el modelo de datos de la película, con métodos `toMap()` para guardar en SQLite y `fromMap()` para recuperar información.
* **[lib/services/db_helper.dart](file:///c:/Users/ACER/Desktop/apm-lab16-sqlite/lib/services/db_helper.dart)**: Clase singleton `DatabaseHelper` encargada de inicializar la base de datos `cinekeep.db`, estructurar la tabla `movies` y encapsular las transacciones CRUD.
* **[lib/screens/movie_list_screen.dart](file:///c:/Users/ACER/Desktop/apm-lab16-sqlite/lib/screens/movie_list_screen.dart)**: Pantalla principal de la watchlist con el dashboard de estadísticas, filtros, barra de búsqueda y lista de tarjetas interactivas.
* **[lib/screens/movie_form_screen.dart](file:///c:/Users/ACER/Desktop/apm-lab16-sqlite/lib/screens/movie_form_screen.dart)**: Formulario premium reutilizable para la creación y edición de películas.
* **[lib/main.dart](file:///c:/Users/ACER/Desktop/apm-lab16-sqlite/lib/main.dart)**: Punto de entrada de la aplicación, configuración de temas oscuros (`ThemeData.dark`) y declaración de la pantalla inicial.
