# Arquitectura - NubaOne

Esta carpeta contiene documentos que describen la estructura del sistema, sus componentes, sus relaciones y las integraciones con servicios externos.

Aquí deben guardarse modelos y diagramas de arquitectura, descripciones de componentes, flujos entre sistemas y detalles de integraciones técnicas. Las decisiones que justifican esta arquitectura deben registrarse como ADR en [`../decisiones/`](../decisiones/).

## Documentos

- [Modelo C4](./c4-model.dsl)
- [Integración con Google Drive](./integracion-google-drive.md)
- [Subida y balanceo de archivos](./subida-archivos.md)

## Cómo visualizar los diagramas C4

El archivo `c4-model.dsl` es texto plano (Structurizr DSL), no una imagen. Para verlo renderizado:

1. Entra a **https://playground.structurizr.com/**
2. Pega el contenido de `./c4-model.dsl` en el editor.
3. Se generan automáticamente las 3 vistas: Contexto, Contenedores y Componentes.
