# Despliegue de arquitectura de macrodatos con Hadoop y MongoDB

Este proyecto demuestra la implementación de una infraestructura de datos distribuida diseñada para gestionar grandes volúmenes de información en entornos empresariales modernos. Se construyó un ecosistema completo utilizando contenedores Docker para orquestar servicios de almacenamiento masivo y bases de datos no relacionales garantizando alta disponibilidad y tolerancia a fallos.

## Tecnologías implementadas

* Apache Hadoop (HDFS): utilizado para la construcción de un lago de datos capaz de almacenar archivos transaccionales masivos en formatos CSV y JSON.
* MongoDB: implementado como repositorio NoSQL orientado a documentos para la ingesta y análisis de registros de ciberseguridad y eventos web.
* Docker y Docker Compose: empleados para la orquestación automatizada de los clústeres distribuidos asegurando la reproducibilidad del entorno.
* Apache Hive y Hue: configurados para habilitar consultas analíticas y proporcionar una interfaz visual de administración del ecosistema.

## Arquitectura del sistema

El proyecto se divide en dos flujos de datos principales que operan de manera simultánea. El primer flujo gestiona la ingesta de información estructurada hacia el sistema de archivos distribuido de Hadoop simulando la consolidación de un lago de datos corporativo. El segundo flujo administra la inserción de eventos semiestructurados en colecciones dinámicas de MongoDB aplicando índices de optimización para acelerar las consultas analíticas y las canalizaciones de agregación.

## Ejecución del entorno

Para reproducir esta infraestructura se requiere ejecutar el archivo de orquestación principal que descargará las imágenes correspondientes y levantará los servicios en segundo plano. Posteriormente se deben ejecutar los scripts de ingesta desarrollados en Bash y JavaScript para poblar las bases de datos con la información sintética de prueba.
