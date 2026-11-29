# Requerimientos no funcionales — NubaOne

---

## Seguridad

| ID | Requerimiento |
|---|---|
| RNF-01 | Las credenciales y tokens de acceso de cada proveedor deben almacenarse cifrados, nunca en texto plano. |
| RNF-02 | El servidor no debe conservar copias de archivos más allá del tiempo estrictamente necesario para completar una transferencia. |
| RNF-03 | El acceso a cada cuenta de almacenamiento debe usar el protocolo de autorización oficial del proveedor (OAuth 2.0), sin almacenar contraseñas del usuario. |
| RNF-04 | Pospuesto fuera del alcance actual: recuperación de cuenta por email y cambio de contraseña. Su futura implementación no debe otorgar acceso a las cuentas de almacenamiento vinculadas sin pasar por su propio proceso de autorización. |
| RNF-13 | Para Google Drive, el sistema debe utilizar el scope OAuth `https://www.googleapis.com/auth/drive`, pero debe excluir unidades compartidas, elementos de "Compartido conmigo", accesos directos y archivos que no pertenezcan al usuario autenticado. |
| RNF-14 | Las credenciales, el catálogo y las operaciones remotas de cada cuenta vinculada deben mantenerse aislados de los de las demás cuentas. |

## Rendimiento y experiencia de uso

| ID | Requerimiento |
|---|---|
| RNF-05 | La subida/descarga de archivos debe mostrar progreso en tiempo real, no solo un estado de "cargando" indefinido. |
| RNF-06 | Los mensajes de error deben ser comprensibles para un usuario no técnico. |

## Disponibilidad y confiabilidad

| ID | Requerimiento |
|---|---|
| RNF-07 | Si un proveedor de nube no responde o está caído, la app debe seguir funcionando con los demás almacenamientos conectados. |
| RNF-08 | El flujo de transferencia de archivos debe cumplir con las 4 propiedades ACID (Atomicidad, Consistencia, Aislamiento, Durabilidad), garantizando en particular que una transferencia interrumpida no deje archivos parciales o corruptos en el destino. |

## Escalabilidad

| ID | Requerimiento |
|---|---|
| RNF-09 | El sistema debe soportar que un usuario conecte varias cuentas del mismo proveedor. |

## Compatibilidad

| ID | Requerimiento |
|---|---|
| RNF-10 | La aplicación debe funcionar en Android 16. |

## Mantenibilidad

| ID | Requerimiento |
|---|---|
| RNF-11 | El código debe estar organizado de forma que agregar un nuevo proveedor de almacenamiento implique escribir un módulo nuevo, no modificar la lógica central de la app. |
| RNF-12 | La arquitectura debe permitir agregar soporte para un nuevo proveedor de nube en el futuro sin rediseñar todo el sistema. |
