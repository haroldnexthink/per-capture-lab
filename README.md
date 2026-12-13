# Captura PER: laboratorio aislado para iPhone

## Revisión v2: examen completo (13/12/2026)

Esta sección sustituye las instrucciones de muestra única que siguen como historia.
Ahora se conservan hasta 45 preguntas numeradas, sus opciones, conflictos y las
120 últimas pantallas distintas (texto, no imágenes). El informe se guarda
atómicamente tras cada muestra y se recupera al reanudar la transmisión.

Iniciar Captura PER Local desde el Centro de control, abrir un único modelo PDF,
recorrerlo de la 1 a la 45 y dejar cada zona quieta al menos 6 segundos. Al cambiar
de zona solapar el número/enunciado de la pregunta; no basta con mostrar únicamente
las opciones restantes. Detener desde iOS, abrir la app y revisar completas por
estructura, incompletas/en revisión y números ausentes. Repetir las zonas pendientes
sin borrar la sesión y exportar el JSON acumulado. Para otro modelo detener primero
y usar Nuevo examen. No mezclar modelos que reinicien la numeración en el mismo PDF.

Completitud estructural: enunciado con al menos 12 caracteres, a/b/c/d no vacías,
final d observado antes de otro número o con puntuación terminal fuera del borde
inferior, y sin lecturas incompatibles detectadas. Esto NO mide exactitud OCR ni
garantiza enunciado semánticamente completo, figuras capturadas o resolución.
Los fragmentos recortados sin número no se asignan por suposición. Las discrepancias
pueden requerir borrar sesión y repetir: no hay corrección manual en esta versión.

OCR Apple Vision local. Ninguna llamada a API, banco de respuestas o producción.
Las pruebas sintéticas en Tests/AccumulatorChecks.swift se ejecutan en el Mac de
GitHub antes de compilar el IPA; falta probar el examen entero en el iPhone real.
El empaquetado incluye una firma ad hoc con los permisos de App Groups para que
AltStore los reconozca al volver a firmar. Conservar la extensión al instalar.

Estado: fuentes preparadas el 10/12/2026. NO compilado, firmado, instalado ni probado en iPhone. No es una aplicación instalable todavía. Entorno actual Windows, sin Xcode ni SDK iOS. Ningún archivo de per-vision se modifica.

## Qué hace

App SwiftUI y extensión ReplayKit Broadcast Upload. El nombre de la extensión es histórico: este código NO sube datos. El usuario inicia y detiene la captura con los controles de iOS. La extensión muestrea como máximo cada 2 segundos y ejecuta Vision local en español e inglés. Ignora audio, guarda solo el último texto y métricas en un App Group. Al volver a la app se puede compartir un JSON. No se resuelven preguntas, no hay banco, API, secretos ni URLs de producción.

Se usa ReplayKit para una prueba mínima compatible desde iOS 16; no presupone disponer de iOS 27. En SDK recientes puede mostrar avisos de obsolescencia. Una integración definitiva podría usar ScreenCaptureKit en sistemas compatibles. No se ha validado ninguna de las dos vías con la cámara Espiando.

## Instalar para probar

Hace falta acceso temporal a un Mac con Xcode y firma Apple para ambos targets. No hace falta Mac durante el uso posterior. Una cuenta gratuita puede no permitir las capacidades App Groups necesarias; no se garantiza firma con Personal Team. No se ha contratado ningún servicio de compilación.

1. En el Mac instalar Xcode desde Apple y XcodeGen desde su distribución oficial (https://github.com/yonaskolb/XcodeGen).
2. Copiar esta carpeta al Mac y ejecutar `xcodegen generate` dentro de ella. Abrir `CapturaPER.xcodeproj`.
3. En ambos targets elegir el mismo equipo de firma. Sustituir `com.perstudy` por un prefijo propio en ambos PRODUCT_BUNDLE_IDENTIFIER; el identificador de extensión debe ser el de la app + `.CapturaExtension`.
4. Registrar un App Group propio, habilitarlo en los dos targets y sustituir `group.com.perstudy.capturelab` tanto en project.yml como en Shared/Storage.swift. Regenerar el proyecto después de cambiar project.yml y revisar Signing & Capabilities.
5. Seleccionar el iPhone 15 Pro, habilitar Developer Mode si Xcode lo solicita, compilar y ejecutar. Los permisos/confianza se aceptan en el propio dispositivo.

Comprobación de compilación sin firma, una vez generado el proyecto en Mac:

`xcodebuild -project CapturaPER.xcodeproj -scheme CapturaPER -sdk iphonesimulator -configuration Debug CODE_SIGNING_ALLOWED=NO build`

La compilación de simulador no valida captura entre apps: usar dispositivo real.

## Prueba antes de comprar, sin cámara ni API

1. Crear una nota con texto de prueba y coordenadas conocidas. Usar material ficticio.
2. Abrir Captura PER, pulsar el botón del sistema y elegir iniciar la transmisión Captura PER Local, con micrófono desactivado.
3. Abrir Notas y mostrar el texto durante 20 segundos; cambiarlo por otro distinto. Probar también en horizontal.
4. Detener desde el indicador de grabación/transmisión de iOS ANTES de volver al laboratorio, para que su propia pantalla no sustituya la última muestra útil.
5. Volver y comprobar fecha reciente, resolución, orientación, OCR correcto y último texto. Compartir el JSON si se necesita revisarlo. Repetir durante 5 minutos para comprobar continuidad en segundo plano.
6. Repetir sin Internet: el reconocimiento de este laboratorio debe funcionar igual. No abrir la aplicación PER de producción para esta prueba: su OCR actual usa API.

Criterio de paso: texto final y coordenadas idénticos al original, sin corte de la extensión durante 5 minutos. No equivale a medir calidad de una cámara, ni precisión de resolución PER. Solo conserva una muestra final, no un historial ni una tasa de exactitud. No mide audio, latencia extremo a extremo ni acceso simultáneo a Internet.

Si la extensión termina, registrar el error y revisar memoria/crash logs en Xcode: Vision dentro de una extensión tiene recursos limitados. No dar la prueba por aprobada por el mero hecho de compilar.

## Hallazgos sobre Espiando

- Producto exacto consultado: https://espiando.es/camaras/camara-espia-wifi/camara-para-examen-profesional/
- La ficha anuncia iOS, vídeo 1080p, batería 3000 mAh y conexión directa; incluye manual en el paquete pero no se ha localizado enlace público a ese manual ni identificador inequívoco de hardware/firmware.
- Vídeo del propio vendedor titulado CONFIGURACIÓN EXPRÉS: paso a paso con tu CÁMARA DE RETRANSMISIÓN DE TEXTO: https://www.youtube.com/watch?v=l2JecpXl8jM . El resultado indexado menciona LookCam Pro para Android. Es un indicio relevante, NO confirmación de la app iOS para la unidad que se entrega actualmente. No se ha podido consultar el vídeo completo desde este entorno.
- Candidata iOS existente en la tienda española: LookCamPro, ID 1073472713, proveedor Yanke Deng, iOS 12+. https://apps.apple.com/es/app/lookcampro/id1073472713 . No confundir con LookCam sin Pro.
- No se ha localizado manual público exacto, SDK o URL de vídeo documentada para ese producto. No se sustituyen por manuales de relojes/cámaras genéricas que usan la misma app.
- No se ha contactado al vendedor.

Antes de comprar se necesita que Espiando confirme: app iOS exacta con enlace/ID; manual de la unidad y revisión actual; vídeo en directo por AP sin router ni nube; si permite grabación de pantalla; distancia de enfoque real para A4; SDK o URL de flujo local si existe. Pedir una demostración/archivo de grabación de pantalla de un iPhone conectado solo a la cámara.

Con cámara física: repetir prueba con su vista previa; medir texto y coordenadas A4 a distancias reales, recortes y orientación, pantalla negra, estabilidad 30 minutos, calentamiento/batería, y WiFi local más datos móviles. La resolución anunciada del sensor no garantiza la resolución de la vista previa capturada. Las pruebas API quedan excluidas hasta autorización específica.

## Límites deliberados

No se ha añadido recorte automático ni voz ni integración con el motor: primero se verifica que llegan muestras útiles entre aplicaciones. El prototipo no hace tráfico de red; por tanto no puede validar consumo/coste API ni la ruta a producción. La validación en Notas no prueba que LookCamPro permita capturar vídeo. El bloqueo de pantalla y la suspensión requieren pruebas independientes.

Documentación Apple: https://developer.apple.com/documentation/replaykit/rpbroadcastsamplehandler y https://developer.apple.com/documentation/screencapturekit/capturing-screen-content-on-ios .
