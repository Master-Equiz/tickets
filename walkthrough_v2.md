# Walkthrough - Subida de Archivos y Base de Conocimientos

## Cambios Implementados

### 1. Subida de Archivos
- **Crear Ticket**: Se añadió un campo para adjuntar archivos (imágenes, PDF, DOC) al crear un ticket.
- **Detalle del Ticket**: Se muestra una lista de los archivos adjuntos en la vista de detalle del ticket.
- **Backend**: Se configuró la lógica para subir archivos al "Bucket" `ticket-attachments` de Supabase y guardar la URL pública en la base de datos.

### 2. Base de Conocimientos (Knowledge Base)
- **Listado**: La página `/kb` muestra los artículos disponibles con búsqueda.
- **Creación**: Se creó la página `/kb/create` (solo visible para administradores) para añadir nuevos artículos.
- **Acceso**: Se añadió un botón "Crear Nuevo Artículo" en la página principal de la KB, visible solo si eres Admin.

## Pasos de Verificación

### Subida de Archivos
1.  Ve a **Dashboard** -> **Crear Ticket**.
2.  Llena los campos y selecciona un archivo en "Adjuntar Archivo".
3.  Envía el ticket.
4.  En el Dashboard, haz clic en el ticket recién creado.
5.  Verifica que aparezca la sección "Adjuntos" con un enlace a tu archivo.

### Base de Conocimientos
1.  Asegúrate de estar logueado como **Admin**.
2.  Ve a `/kb` (puedes escribir la URL o añadir un enlace en el menú si lo deseas).
3.  Haz clic en **"Crear Nuevo Artículo"**.
4.  Crea un artículo de prueba.
5.  Verifica que aparezca en la lista principal y que el buscador funcione.
