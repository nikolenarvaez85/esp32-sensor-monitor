# Blueprint: Proyecto ESP32 Monitoreo de Sensores

## Visión General

Este proyecto consiste en una aplicación de Flutter para monitorear en tiempo real los datos de un ESP32. El ESP32 está conectado a una celda de carga (para medir peso) y a un potenciómetro (para medir ángulo).

La aplicación mostrará los siguientes valores:
-   **Celda de Carga:** Peso en gramos y voltaje.
-   **Potenciómetro:** Ángulo y voltaje.

La solución completa permitirá la visualización de datos en la web, en una APK de Android, y se integrará con Node-RED.

## Diseño y Estilo

La aplicación tendrá un diseño moderno, limpio y fácil de leer, utilizando los principios de Material Design 3.

-   **Paleta de Colores:** Usaremos una paleta basada en un color primario azul, con colores de acento para dar énfasis a los datos.
-   **Tipografía:** Fuentes claras y legibles, con jerarquía visual para destacar los valores importantes.
-   **UI:** La interfaz se organizará en tarjetas (Cards), donde cada tarjeta mostrará la información de un sensor (celda de carga y potenciómetro) con iconos representativos.
-   **Interactividad:** Aunque la app es principalmente de visualización, se sentarán las bases para futuras interacciones.

## Plan de Implementación Actual

1.  **Configurar el Entorno de Flutter:** Añadir las dependencias necesarias para la gestión de estado (`provider`).
2.  **Crear un Simulador de Datos:** Ya que no tenemos el ESP32 físico, crearemos una clase en Dart que simule el envío de datos en tiempo real. Esto nos permitirá construir y probar toda la interfaz de usuario.
3.  **Diseñar la Interfaz de Usuario (UI):**
    *   Crear la pantalla principal que contendrá las tarjetas de visualización.
    *   Diseñar una tarjeta para la "Celda de Carga" que muestre el peso y el voltaje.
    *   Diseñar una tarjeta para el "Potenciómetro" que muestre el ángulo y el voltaje.
4.  **Integrar la UI con el Simulador de Datos:** Usar el paquete `provider` para que la interfaz de usuario se actualice automáticamente cada vez que el simulador genere nuevos datos.
5.  **Añadir Tema (Claro/Oscuro):** Implementar un selector de tema para que el usuario pueda elegir entre modo claro y oscuro.
