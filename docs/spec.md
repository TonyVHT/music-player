# MusicFlow — Especificación del proyecto

- **Nombre:** Reproductor de Música (MusicFlow)
- **Package:** `com.tonyvht.musicflow`
- **Plataformas:** Android e iOS; publicación inicial en Google Play. La distribución en App Store queda condicionada a resolver la licencia (sección 7).
- **Autor:** Tony Villegas Hurtado
- **Licencia:** GNU GPL v3 o posterior (`GPL-3.0-or-later`, código abierto con copyleft)
- **Versión del documento:** 1.2
- **Fecha:** 22 de diciembre de 2026

---

## 1. De qué se trata

MusicFlow es un reproductor para la música que ya tienes guardada en el teléfono. No pide cuenta, no necesita internet y no manda nada a ningún servidor. Abres la app, encuentras tu música ordenada, la escuchas y ajustas el sonido a tu gusto con el ecualizador.

Además, es un proyecto de **código abierto**: cualquiera puede revisar cómo funciona, usar el código y proponer mejoras. Quien redistribuya la app, con o sin modificaciones, debe cumplir la GPL: facilitar el código fuente correspondiente, mantener los avisos de autoría y licencia y señalar los cambios realizados. Esto también aplica a versiones publicadas en Google Play; la sección 7 detalla el alcance.

Este documento describe la **versión final** del producto. Todo lo que aparece aquí tiene que estar terminado y probado antes de publicar; lo que no entra está en la sección 8.

### Quién la usa

Hay un solo actor, el **oyente**: la persona que tiene archivos MP3 en su teléfono y quiere explorarlos, organizarlos y escucharlos.

---

## 2. Qué hace la app (requerimientos funcionales)

### Biblioteca

| ID | Requerimiento |
| :--- | :--- |
| **RF-01** | **Escaneo en Android.** Cuando el oyente da permiso para leer audio, la app busca los MP3 del teléfono y los muestra. También se puede volver a escanear a mano. Los tonos, las notificaciones y los audios de menos de 30 segundos no se incluyen. |
| **RF-02** | **Importación en iOS.** El oyente elige archivos o carpetas desde *Archivos* y la app guarda una copia propia, para que la música siga disponible aunque se mueva el original. |
| **RF-03** | **Metadatos.** De cada canción se leen título, artista, artista del álbum, álbum, género, número de pista, duración y carátula. Si falta algo, se aplica RN-05. |
| **RF-15** | **Exploración.** La biblioteca se puede recorrer por canciones, álbumes, artistas y géneros, y ordenar por título, artista o fecha en que se agregó. |
| **RF-16** | **Búsqueda.** El oyente puede buscar por título, artista o álbum. Los resultados aparecen mientras escribe, sin importar mayúsculas ni acentos. |
| **RF-17** | **Borrar canciones importadas (iOS).** El oyente puede eliminar las copias que importó para liberar espacio. La app pide confirmación y avisa de que el archivo original no se toca y se quitarán las referencias según RN-13. Si la copia está sonando, se detiene antes de borrarla. Si el borrado falla, se conservan sus referencias y se informa del error. |

### Reproducción

| ID | Requerimiento |
| :--- | :--- |
| **RF-04** | **Controles.** Reproducir, pausar, pasar a la siguiente, volver a la anterior y moverse por la canción con la barra de progreso. |
| **RF-18** | **Cola.** El oyente puede ver lo que sigue, reordenarlo, quitar canciones y agregar otras, ya sea al final o para que suenen a continuación. |
| **RF-19** | **Aleatorio y repetición.** Se puede activar el modo aleatorio y repetir la cola completa o una sola canción. Sin repetición, la música se detiene al terminar la última canción. |
| **RF-20** | **Continuar donde te quedaste.** Al volver a abrir la app se recuperan la cola, la canción y el punto en que iba. Queda en pausa: nunca empieza a sonar sola. |
| **RF-05** | **Segundo plano.** La música sigue al salir de la app o bloquear la pantalla. Se puede controlar desde la notificación, la pantalla de bloqueo, los auriculares o un dispositivo Bluetooth. |
| **RF-06** | **Interrupciones.** La música se pausa al perder el foco de audio, recibir una interrupción del sistema o desconectarse los auriculares, incluido Bluetooth. Tras una interrupción temporal, como una llamada, solo se reanuda si estaba sonando antes, el sistema permite continuar y se recuperó el foco de audio. Una pausa manual, una desconexión o una pérdida permanente del foco cancela esa reanudación, aunque ocurra durante la llamada: espera a que el oyente pulse *play*. No se solicita acceso al estado de llamadas. |

### Ecualizador

| ID | Requerimiento |
| :--- | :--- |
| **RF-21** | **Ajuste por bandas.** El ecualizador tiene 10 bandas (31, 62, 125, 250 y 500 Hz; 1, 2, 4, 8 y 16 kHz), cada una de −12 a +12 dB, en pasos de 0.5 dB. Usa el mismo procesamiento digital en ambas plataformas, definido en la sección 7. Los cambios se oyen al momento, sin cortar la canción. |
| **RF-22** | **Preajustes incluidos.** La app trae Plano, Rock, Pop, Jazz, Clásica, Electrónica, Hip-hop, Más graves, Más agudos y Voz, con las ganancias de la sección 7. Al elegir uno se activa la preamplificación automática; el interruptor general del ecualizador conserva su estado. |
| **RF-23** | **Preajustes propios.** El oyente puede guardar sus ajustes con un nombre, renombrarlos, modificarlos y eliminarlos, según RN-09. |
| **RF-24** | **Encender, apagar y restablecer.** Un interruptor permite comparar el sonido con y sin ecualizador, y un botón devuelve todas las bandas a 0 dB. |
| **RF-25** | **Preamplificación.** Un control general de −12 a 0 dB, en pasos de 0.5 dB, con opción automática según RN-12. Un limitador al final de la cadena evita el recorte digital de salida al sumar bandas. Esto no corrige la distorsión que ya contenga el archivo ni la introducida por el dispositivo de salida. |

### Playlists, favoritos e historial

| ID | Requerimiento |
| :--- | :--- |
| **RF-07** | **Playlists propias.** El oyente puede crearlas, renombrarlas, eliminarlas y agregar, quitar o reordenar sus canciones, según RN-02, RN-03 y RN-04. |
| **RF-08** | **Playlists automáticas.** La app arma playlists por género, artista y álbum, y las actualiza cuando cambia la biblioteca. |
| **RF-09** | **Canciones favoritas.** El oyente puede marcarlas y desmarcarlas. |
| **RF-10** | **Álbumes favoritos.** Lo mismo, con álbumes completos. |
| **RF-11** | **Canciones recientes.** Lista de lo último que se escuchó, de lo más nuevo a lo más antiguo. |
| **RF-12** | **Álbumes recientes.** La misma idea, con álbumes. |

### Cuando algo sale mal

| ID | Requerimiento |
| :--- | :--- |
| **RF-13** | **Permisos denegados.** La app explica con claridad qué no podrá hacer y ofrece un botón para ir a los ajustes. |
| **RF-14** | **Archivos dañados o desaparecidos.** La app salta la canción, avisa al oyente y sigue con la siguiente. Si no queda ninguna que se pueda reproducir, se detiene. En ningún caso se cierra. |

---

## 3. Qué tan bien debe hacerlo (requerimientos no funcionales)

Las pruebas de rendimiento usan una colección fija de **5,000 MP3**, con CBR y VBR de 32 a 320 kbps, distintas duraciones y carátulas, disponible con licencia que permita redistribuirla. Su manifiesto registra archivos, tamaños, duración y SHA-256. La biblioteca ya debe estar indexada; el primer escaneo se mide por separado y no entra en el tiempo de arranque.

Se proponen como equipos físicos de referencia un **Samsung Galaxy A13 SM-A135F, variante de 4 GB de RAM, con Android 13**, y un **iPhone SE de 3.ª generación con iOS 16**. Antes de tomar la primera medición, el informe debe registrar la versión exacta del sistema y su compilación, espacio disponible, versión de la app, Flutter y motor; esos valores quedan fijos para comparar resultados. Si esos equipos no están disponibles, se actualiza esta especificación antes de establecer la línea base. No se presentan estos resultados como pruebas ya realizadas.

Las latencias y la memoria se miden en *release*, y los tiempos de cuadros en *profile*, con batería superior al 50 %, ahorro de energía apagado, pantalla a 60 Hz y sin otras apps reproduciendo audio. Las latencias usan la salida integrada; Bluetooth se comprueba funcionalmente por separado. El ecualizador se prueba apagado y encendido con Rock; ambos estados deben cumplir.

| ID | Tema | Qué se espera | Cómo se comprueba |
| :--- | :--- | :--- | :--- |
| **RNF-01** | Inicio de la música | Una canción empieza a sonar en **1 segundo o menos** desde que se toca. | Veinte selecciones de archivos distintos de la colección fija, con el motor listo. Medir desde el toque hasta la primera salida audible y registrar las 20 latencias; todas deben cumplir. |
| **RNF-02** | Arranque | La pantalla principal aparece en **2 segundos o menos** al abrir la app en frío. | Promedio de 10 arranques. |
| **RNF-03** | Fluidez y memoria | La lista de **5,000 canciones** se desplaza con presupuesto de **16.67 ms por cuadro**, menos del 1 % de cuadros con *jank* y **200 MiB de memoria residente del proceso** como máximo. | Tres recorridos de 60 segundos con un gesto automatizado fijo y música reproduciéndose. En *profile*, registrar con Flutter DevTools los cuadros cuyo tiempo de UI o rasterizado supere 16.67 ms. Medir por separado en *release* el pico de RSS, incluyendo memoria nativa del motor, durante los mismos recorridos. Cada recorrido debe cumplir. |
| **RNF-04** | Compatibilidad | Funciona en **Android 8.0 (API 26)** e **iOS 16.0** en adelante, sin desbordamientos en pantallas de 4.7" a 6.9". | Pruebas en las versiones y tamaños límite. |
| **RNF-05** | Formatos | Reproduce MP3 CBR y VBR de 32 a 320 kbps. Lee etiquetas ID3v1, ID3v2.3 e ID3v2.4 con texto en ISO-8859-1, UTF-16 y UTF-8. | Colección de archivos de prueba con acentos, ñ y otros alfabetos. |
| **RNF-06** | Integridad | Los MP3 originales nunca se modifican y la base de datos resiste un cierre inesperado. | Cierres forzados durante la escritura y comparación de *hash* de los archivos. |
| **RNF-07** | Accesibilidad | Respeta las áreas seguras, usa botones de al menos 48×48 dp (Android) y 44×44 pt (iOS), mantiene un contraste mínimo de 4.5:1 y funciona con TalkBack y VoiceOver, incluidas las bandas del ecualizador. | Accessibility Scanner, Accessibility Inspector y recorrido manual con lector de pantalla. |
| **RNF-08** | Privacidad | Funciona por completo sin conexión y no envía audio, metadatos ni datos de uso. | Prueba en modo avión y revisión del tráfico de red. |
| **RNF-09** | Permisos | Solo pide lo necesario para leer audio y reproducir en segundo plano. La versión publicada en Android no incluye el permiso de internet. | Revisión del `AndroidManifest.xml` final y de `Info.plist`. |
| **RNF-10** | Calidad del código | `flutter analyze` termina sin errores ni advertencias, y la lógica de negocio tiene al menos un 80 % de cobertura de pruebas. | Verificación en CI antes de integrar a la rama principal. |
| **RNF-11** | Ecualizador | Un cambio se escucha en **200 ms o menos**, sin chasquidos ni cortes. La respuesta digital de ambos motores difiere como máximo **0.5 dB entre 20 Hz y 20 kHz** para el mismo ajuste. | Veinte cambios de banda con medición de latencia; todos deben cumplir. Comparar la salida PCM del mismo barrido a 48 kHz y −30 dBFS, con igual configuración y sin activar el limitador. Comprobar todos los preajustes y escuchar las transiciones. Probar aparte la limitación con señales próximas a 0 dBFS: ningún pico de muestra debe superar −1 dBFS con el ecualizador encendido. |
| **RNF-12** | Código abierto | El código propio se publica bajo **GPL-3.0-or-later**. Las dependencias, incluidos los binarios nativos y sus componentes, deben ser de código abierto y compatibles con la distribución de la obra bajo GPLv3. Cada publicación facilita su código fuente correspondiente y conserva los avisos de terceros. | Inventario de versiones y licencias en CI; revisión de los artefactos nativos y del paquete de fuentes de cada versión. Cumplir la sección 7 antes de distribuir. |
| **RNF-13** | Publicación Android | El AAB firmado cumple las políticas vigentes de Google Play, incluye `arm64-v8a` y soporta páginas de memoria de **16 KB** en todas sus bibliotecas nativas, incluido Flutter, SQLite y libmpv. | Revisar el AAB y los APK generados, ejecutar en un entorno de 16 KB y completar las comprobaciones de Play Console antes de producción. `minSdk` y `targetSdk` se fijan por separado según la sección 7. |

---

## 4. Reglas de negocio

| ID | Regla |
| :--- | :--- |
| **RN-01** | No hace falta crear una cuenta ni iniciar sesión para usar la app. |
| **RN-02** | El nombre de una playlist tiene entre **1 y 25 caracteres percibidos por el usuario (grupos de grafemas Unicode)**, después de quitar los espacios del inicio y del final. Un emoji compuesto cuenta como un carácter. |
| **RN-03** | El nombre admite letras de cualquier idioma, números, espacios, signos y emojis, pero no saltos de línea. No puede haber dos playlists con el mismo nombre, sin distinguir mayúsculas de minúsculas. |
| **RN-04** | Una playlist propia admite hasta **1,000 canciones**. |
| **RN-05** | Si faltan metadatos, el título es el nombre del archivo, el artista y el álbum son «Desconocido», el género es «Otros» y se usa una carátula predeterminada. |
| **RN-06** | El historial guarda hasta **50 canciones** y **20 álbumes**, sin repetidos: si algo vuelve a sonar, pasa al primer lugar. Una canción cuenta como escuchada a los 10 segundos, o al terminar si dura menos. |
| **RN-07** | Borrar una playlist o quitar algo de favoritos nunca elimina el archivo de música. |
| **RN-08** | Un álbum se identifica por su nombre **y** el artista del álbum; si este falta, se usa el artista de la canción. Así no se mezclan discos distintos que se llaman igual. |
| **RN-09** | Se pueden guardar hasta **20 preajustes propios** de ecualizador. Sus nombres siguen RN-02 y RN-03. Los incluidos no se modifican ni se eliminan: si el oyente cambia uno, se guarda como nuevo. |
| **RN-10** | El ecualizador se aplica a toda la música y conserva su último estado al cerrar la app. La primera vez viene apagado y en Plano. |
| **RN-11** | La app incluye una pantalla «Acerca de» con `Copyright (C) 2026 Tony Villegas Hurtado`, la licencia GPL v3 o posterior, el aviso de ausencia de garantía, los derechos de redistribución y un acceso a los textos legales completos sin conexión. Incluye el enlace al código fuente correspondiente a esa versión y las licencias de todos sus componentes, incluido libmpv. Abrir enlaces externos es una acción explícita del oyente mediante el navegador del sistema. |
| **RN-12** | La preamplificación automática es el negativo de la mayor ganancia positiva de las bandas: `−max(0, g1, …, g10)` dB. La cadena es preamplificación → diez bandas → limitador con techo de −1 dBFS, ataque de 5 ms, liberación de 50 ms y ganancia automática de compensación desactivada. El limitador también funciona en modo manual, porque las bandas pueden sumar ganancia. Apagar el ecualizador omite toda la cadena; restablecer deja las bandas a 0 dB y la preamplificación en automática. |
| **RN-13** | Al eliminar una copia importada se quitan sus entradas de la biblioteca, playlists, favoritos, historial y cola, conservando el orden de las demás. Los álbumes sin canciones desaparecen también de favoritos e historial. Si era la canción actual, se selecciona la siguiente disponible, desde el inicio y en pausa; si no queda ninguna, la cola queda vacía. Las referencias se actualizan en una transacción de base de datos después de borrar la copia. Si la app se cierra entre ambas operaciones, al arrancar reconcilia los archivos ausentes y completa la limpieza antes de restaurar la cola. |

---

## 5. Casos de uso

| ID | Caso de uso | Relacionado con |
| :--- | :--- | :--- |
| **CU-01** | Cargar o importar la biblioteca | RF-01, RF-02, RF-03, RF-13, RF-14, RN-05 |
| **CU-02** | Reproducir y controlar una canción | RF-04, RF-05, RF-06, RF-14, RF-20 |
| **CU-03** | Crear una playlist | RF-07, RN-02, RN-03 |
| **CU-04** | Editar una playlist | RF-07, RN-02, RN-03, RN-04 |
| **CU-05** | Eliminar una playlist | RF-07, RN-07 |
| **CU-06** | Explorar playlists automáticas | RF-03, RF-08, RN-05, RN-08 |
| **CU-07** | Guardar una canción en favoritos | RF-09 |
| **CU-08** | Quitar una canción de favoritos | RF-09, RN-07 |
| **CU-09** | Guardar o quitar un álbum de favoritos | RF-10, RN-07, RN-08 |
| **CU-10** | Consultar lo escuchado recientemente | RF-11, RF-12, RN-06, RN-08 |
| **CU-11** | Explorar y buscar en la biblioteca | RF-15, RF-16, RN-08 |
| **CU-12** | Manejar la cola, el aleatorio y la repetición | RF-18, RF-19 |
| **CU-13** | Ajustar el sonido con el ecualizador | RF-21, RF-22, RF-24, RF-25, RN-10, RN-12 |
| **CU-14** | Administrar preajustes propios | RF-23, RN-09 |
| **CU-15** | Eliminar canciones importadas en iOS | RF-17, RN-13 |
| **CU-16** | Consultar el código y las licencias | RNF-12, RN-11 |

---

## 6. Criterios de aceptación principales

**CU-01 · El oyente niega el permiso**
- **Dado** que la app pide permiso para leer audio en Android,
- **cuando** el oyente lo niega,
- **entonces** ve por qué hace falta y un botón para ir a los ajustes, y la app sigue abierta.

**CU-02 · Un archivo ya no existe**
- **Dado** que hay una cola en reproducción,
- **cuando** le toca el turno a una canción que fue borrada del teléfono,
- **entonces** la app la salta, avisa y reproduce la siguiente.

**CU-02 · Entra una llamada**
- **Dado** que hay música sonando,
- **cuando** entra una llamada,
- **entonces** la música se pausa y, al terminar la interrupción, continúa desde el mismo punto solo si el sistema permite reanudar, se recuperó el foco y no ocurrió ningún evento que cancele la reanudación según RF-06.

**CU-02 · Se desconectan los auriculares durante una llamada**
- **Dado** que una llamada interrumpió la música que sonaba por auriculares,
- **cuando** se desconectan los auriculares y después termina la llamada,
- **entonces** la app conserva la canción y la posición, pero sigue en pausa hasta que el oyente pulse *play*.

**CU-03 · Nombre demasiado largo**
- **Dado** que el oyente está creando una playlist,
- **cuando** intenta guardar un nombre de más de 25 caracteres,
- **entonces** la app no lo guarda y le indica que el máximo son 25.

**CU-11 · Búsqueda sin acentos**
- **Dado** que existe una canción llamada «Corazón»,
- **cuando** el oyente escribe «corazon»,
- **entonces** la canción aparece en los resultados.

**CU-13 · Cambio en vivo**
- **Dado** que hay una canción sonando con el ecualizador encendido,
- **cuando** el oyente mueve una banda,
- **entonces** oye el cambio en 200 ms o menos y la canción no se interrumpe.

**CU-13 · El ajuste se conserva**
- **Dado** que el oyente eligió el preajuste Rock y encendió el ecualizador,
- **cuando** cierra la app y la vuelve a abrir,
- **entonces** Rock sigue seleccionado y el ecualizador sigue encendido; la cola se restaura en pausa y el ajuste se aplica cuando el oyente reproduce.

**CU-13 · Ganancias y protección de salida**
- **Dado** que el ecualizador está encendido,
- **cuando** se selecciona cada preajuste incluido y se reproduce la colección de señales de prueba,
- **entonces** las diez ganancias coinciden con la tabla de la sección 7, la preamplificación sigue RN-12 y los picos de salida cumplen RNF-11.

**CU-14 · Cambiar un preajuste incluido**
- **Dado** que el oyente modificó las bandas de Jazz,
- **cuando** decide guardar,
- **entonces** la app le pide un nombre para crear uno propio y Jazz queda como estaba.

**CU-15 · Eliminar la canción actual**
- **Dado** que una copia importada está sonando y pertenece a una playlist, favoritos e historial,
- **cuando** el oyente confirma que quiere eliminarla,
- **entonces** la reproducción se detiene, se borra solo la copia de la app, se limpian sus referencias y se selecciona la siguiente canción en pausa, según RN-13.

**CU-16 · Código correspondiente a una versión publicada**
- **Dado** que se va a distribuir una versión de MusicFlow,
- **cuando** se revisan «Acerca de», la ficha de Google Play y la publicación del repositorio,
- **entonces** los enlaces identifican el mismo código de versión y permiten descargar sin coste sus fuentes correspondientes, con instrucciones de compilación, avisos de autoría y licencias, sin incluir las claves de firma del autor.

---

## 7. Decisiones de diseño

| Área | Elección | Por qué |
| :--- | :--- | :--- |
| **Framework** | Flutter, versión base indicada abajo | Un solo código para Android e iOS. |
| **Estado e inyección de dependencias** | Riverpod | Estado reactivo, dependencias verificadas al compilar y pruebas sencillas. |
| **Base de datos** | Drift (SQLite) | Consultas tipadas y reactivas, con migraciones. Guarda biblioteca, playlists, favoritos, historial, cola y preajustes. |
| **Motor de audio** | `mpv_audio_kit` con el libmpv LGPL incluido, sujeto a prototipo | Misma cadena de filtros en Android e iOS y API para sesiones multimedia. El prototipo comprueba las funciones requeridas. |
| **Acceso al motor** | Interfaz propia `AudioEngine` | El resto de la app no depende del paquete, así que se puede cambiar sin rehacerla. |
| **Licencia** | GPL-3.0-or-later | Exige facilitar fuentes correspondientes al redistribuir la obra y sus modificaciones, conservando los avisos de autoría. |
| **Archivos en iOS** | Copia en la app con **ruta relativa** | La ruta absoluta del contenedor puede cambiar al actualizar la app. |

### Versiones y licencias de la base técnica

Últimas versiones estables verificadas el **22 de diciembre de 2026**, sin versiones beta, de desarrollo ni candidatas de lanzamiento. Son la base propuesta para implementar y probar; no se ha compilado todavía una app con esta combinación. Los enlaces apuntan a versiones concretas y no a una etiqueta cambiante `latest`.

| Componente | Versión base | Licencia | Uso |
| :--- | :--- | :--- | :--- |
| [Flutter](https://github.com/flutter/flutter/releases/tag/3.50.4) | **3.50.4**, canal estable | BSD-3-Clause para Flutter; conservar los avisos de sus componentes | Interfaz y compilación. Usar el Dart incluido en el SDK; debe cumplir `>=3.12.0 <4.0.0`. |
| [flutter_riverpod](https://pub.dev/packages/flutter_riverpod/versions/3.5.0) | **3.5.0** | MIT | Estado e inyección de dependencias. Usar inicialmente la API sin generador. |
| [drift](https://pub.dev/packages/drift/versions/2.36.0) | **2.36.0** | MIT | Persistencia de la biblioteca y del estado. |
| [drift_dev](https://pub.dev/packages/drift_dev/versions/2.36.0) | **2.36.0** | MIT | Generación de código durante el desarrollo. |
| [sqlite3 para Dart](https://pub.dev/packages/sqlite3/versions/3.9.3) | **3.9.3** | MIT para el paquete; SQLite declara su código de dominio público | Acceso nativo a SQLite. Inventariar también la versión real del binario SQLite incluido. |
| [mpv_audio_kit](https://pub.dev/packages/mpv_audio_kit/versions/0.9.0) | **0.9.0** | BSD-3-Clause para el paquete; **LGPL-3.0-or-later** para el libmpv incluido, con avisos de sus componentes | Reproducción, metadatos, efectos y controles multimedia. Requiere Flutter `>=3.41.0` y Dart `^3.10.0`, cubiertos por la base elegida. |

Las licencias MIT y BSD de las dependencias **se conservan**: la GPL del proyecto no cambia sus avisos ni la titularidad de terceros. Se usa el binario LGPL que distribuye esa versión de `mpv_audio_kit`, sin activar la compilación GPL con Rubber Band, porque esta app no necesita ese efecto. Tanto LGPLv3 como GPLv3 son código abierto; esta elección reduce componentes innecesarios, no implica que GPL esté prohibida en Google Play. El proveedor detalla las obligaciones sobre libmpv en [su documentación de licencias](https://pub.dev/packages/mpv_audio_kit/versions/0.9.0#licenses).

Al crear la app se fijan estas versiones directas en `pubspec.yaml` y se guarda `pubspec.lock` con todas las transitivas. La versión y revisión exactas de Flutter se registran en CI. El generador de compilación y los futuros paquetes de archivos o permisos se eligen y fijan después de resolver dependencias; deben pasar la misma revisión. El acceso Android se basa en `MediaStore` y URI `content://`; iOS usa el selector de documentos del sistema. Puede implementarse mediante canales nativos propios si ningún paquete mantenido cumple lo necesario.

Antes de aprobar una base técnica, CI debe resolver las dependencias, ejecutar generación, análisis y pruebas y construir el AAB de *release*. Se conservan los identificadores y fuentes de las bibliotecas nativas realmente empaquetadas, porque el `pubspec.lock` por sí solo no describe todo su contenido. No se afirma que una dependencia sea apta para publicar solo por tener licencia abierta.

### Definición del ecualizador

La cadena usa PCM flotante a **48 kHz** y diez filtros de realce/atenuación (*peaking*) en cascada, con **Q = √2**, las frecuencias de RF-21 y las mismas ganancias en cada canal. Ambas plataformas usan esta cadena de libmpv/FFmpeg. El remuestreo y la conversión a la salida del dispositivo se hacen fuera de la comparación digital de RNF-11. Las transiciones suavizan cambios de ganancia para cumplir el límite de 200 ms sin chasquidos.

Las ganancias de los preajustes, en **dB**, son decisiones de producto; no dependen de los preajustes del fabricante del teléfono:

| Preajuste | 31 Hz | 62 Hz | 125 Hz | 250 Hz | 500 Hz | 1 kHz | 2 kHz | 4 kHz | 8 kHz | 16 kHz |
| :--- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| Plano | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| Rock | 4 | 3 | 2 | 0 | −2 | −1 | 1 | 3 | 4 | 3 |
| Pop | −1 | 1 | 2 | 3 | 2 | 0 | −1 | −1 | 1 | 2 |
| Jazz | 3 | 2 | 1 | 0 | −1 | 0 | 1 | 2 | 3 | 2 |
| Clásica | 2 | 1 | 0 | 0 | −1 | −1 | 0 | 1 | 2 | 3 |
| Electrónica | 5 | 4 | 2 | 0 | −2 | −1 | 1 | 2 | 4 | 4 |
| Hip-hop | 5 | 4 | 3 | 1 | 0 | −1 | 0 | 1 | 2 | 1 |
| Más graves | 6 | 5 | 4 | 2 | 0 | 0 | 0 | 0 | 0 | 0 |
| Más agudos | 0 | 0 | 0 | 0 | 0 | 1 | 2 | 4 | 5 | 6 |
| Voz | −3 | −2 | −1 | 0 | 2 | 4 | 4 | 2 | 0 | −2 |

La preamplificación y el limitador siguen RN-12. Un preajuste propio guarda las diez ganancias, el modo automático o manual y el valor manual de preamplificación. El interruptor general es independiente del preajuste y también se conserva.

### Validación del motor de audio

El ecualizador condiciona esta elección, por lo que el motor se prueba **antes** de construir el resto. El prototipo debe demostrar, en los dos teléfonos de referencia:

1. Las 10 bandas funcionando en vivo y sin cortes.
2. Reproducción con la pantalla bloqueada y controles del sistema.
3. Pausa y reanudación correctas ante llamadas y desconexión de auriculares.
4. Cumplimiento de RNF-01, RNF-03 y RNF-11.
5. Restauración en pausa, limpieza de archivos ausentes y cancelación de la reanudación al desconectar auriculares durante una llamada.
6. Compilación del AAB con todas las bibliotecas nativas compatibles con páginas de 16 KB y permisos mínimos.
7. Cumplimiento de las licencias reales del paquete y del libmpv incluido: textos, fuentes correspondientes y posibilidad de reconstruir una variante con la biblioteca sustituida y firma propia, conforme a las obligaciones aplicables. La comprobación incluye componentes de FFmpeg y no se limita a la licencia BSD del envoltorio Dart.

**Si no lo supera**, se bloquea la elección del motor y se prepara otro prototipo detrás de `AudioEngine`, con la misma cadena digital y requisitos. No se adopta automáticamente el ecualizador nativo de Android: sus bandas dependen de la implementación y no garantizan RF-21. Cualquier cambio en bandas, latencia o plataformas requiere actualizar esta especificación y sus pruebas antes de aprobarse.

### Licencia del proyecto y redistribución

El código propio se ofrece bajo **GNU GPL v3 o posterior**, identificador SPDX `GPL-3.0-or-later`. Se conserva el aviso `Copyright (C) 2026 Tony Villegas Hurtado`; cada colaborador conserva la autoría de sus aportes. La referencia normativa es el [texto de GPL-3.0-or-later](https://spdx.org/licenses/GPL-3.0-or-later.html), especialmente sus secciones 4, 5 y 6; este resumen no agrega restricciones.

- Se permite usar, estudiar, modificar, redistribuir y vender la app. Nadie está obligado a modificarla antes de redistribuirla.
- Al redistribuir binarios, también una copia sin cambios o una versión en Google Play, debe facilitarse a sus destinatarios el **código fuente correspondiente a esa versión**, bajo los términos de GPL. Esto incluye modificaciones y scripts necesarios para construirla; conservar solo un enlace al proyecto original no cubre cambios ajenos.
- Deben conservarse los avisos de copyright y licencia, incluirse la GPL e identificarse los cambios y su fecha. «Acerca de» muestra los avisos legales de RN-11. Esto no equivale a exigir publicidad, pagos, aprobación previa ni un crédito especial en la ficha de la tienda.
- Las modificaciones de uso privado no obligan a publicar nada. No se exige enviar un *pull request* al autor; facilitar fuentes a los destinatarios satisface el alcance correspondiente de GPL, y estos pueden volver a redistribuirlas.
- El proyecto oficial publicará las fuentes en un repositorio público, con una etiqueta por versión y un archivo descargable del código correspondiente. Las contribuciones se aceptan bajo la misma licencia; una licencia alternativa futura requiere contar con los derechos de todos los aportes y componentes afectados.

MIT también conserva los avisos de autoría, pero permite redistribuir versiones modificadas sin entregar sus fuentes. Por eso se elige GPL para el objetivo de mantener abiertas las versiones distribuidas, como muestran las condiciones de [GPLv3](https://choosealicense.com/licenses/gpl-3.0/) y [MIT](https://choosealicense.com/licenses/mit/).

### Publicación en Google Play e iOS

**Google Play es el canal inicial de publicación.** La licencia abierta permite distribución comercial, pero la aceptación depende además de las políticas de la tienda y del AAB final. Antes de subir cada versión:

1. Mantener `minSdk = 26` para Android 8.0 y configurar por separado `targetSdk` y `compileSdk`. A la fecha de este documento, las nuevas apps y actualizaciones deben apuntar a **API 36 o superior**; comprobar el [requisito oficial vigente](https://support.google.com/googleplay/android-developer/answer/11926878) en cada publicación.
2. Generar un AAB firmado e incluir `arm64-v8a`. Comprobar la [compatibilidad con páginas de 16 KB](https://developer.android.com/guide/practices/page-sizes) de todas las bibliotecas nativas y probar instalación y reproducción en ese entorno.
3. Solicitar lectura de audio con `READ_MEDIA_AUDIO` en API 33 o posterior y `READ_EXTERNAL_STORAGE` con `maxSdkVersion=32` en las versiones anteriores soportadas. Declarar el servicio de reproducción y los permisos de servicio en primer plano que exija el SDK objetivo. No pedir acceso total al almacenamiento ni permisos de llamadas. Verificar RF-05 y RF-13 con notificaciones permitidas y denegadas.
4. Revisar el manifiesto combinado del AAB: debe carecer de `INTERNET` aunque una dependencia lo declare. Completar la sección de seguridad de datos y aportar una política de privacidad accesible según las [políticas de datos de usuario de Google Play](https://support.google.com/googleplay/android-developer/answer/10144311), describiendo con precisión el acceso local al audio y la ausencia de recopilación.
5. Publicar junto a la versión el archivo de fuentes correspondientes, las instrucciones para compilar con firma propia, el inventario de dependencias y los textos legales. Enlazarlo desde la ficha y desde «Acerca de». Conservar fuentes, parches y scripts de construcción de las bibliotecas nativas; un enlace a la versión más reciente de terceros no sustituye las fuentes exactas usadas.

**iOS se mantiene como objetivo técnico**, con importación y reproducción local. La publicación en App Store **no se da por resuelta con GPL**: antes debe revisarse si sus condiciones de distribución permiten cumplir la GPL y las licencias de las bibliotecas. Si hiciera falta una autorización o licencia alternativa, debe obtenerse de todos los titulares afectados. Cambiar la licencia del código propio no elimina las obligaciones LGPL del motor. Esa decisión se documentará antes de comprometer la publicación en dicha tienda.

### Repositorio público

El repositorio incluye:

- `LICENSE`, con el texto íntegro de GPLv3; el aviso de aplicación en `README.md` y en el código especifica «v3 o posterior».
- `README.md`, con capturas, instrucciones para compilar y estado del proyecto.
- `CONTRIBUTING.md`, con la forma de reportar errores y proponer cambios.
- `THIRD_PARTY_LICENSES.md`, con las licencias de terceros.
- `pubspec.lock`, al crear la app, y un inventario por versión de dependencias Dart y bibliotecas nativas con sus licencias y fuentes.
- Etiquetas de versión y archivos de fuentes correspondientes a cada binario distribuido, con instrucciones de compilación.

Nunca se suben claves de firma, contraseñas ni música con derechos de autor. Los MP3 de prueba son propios o de uso libre.

---

## 8. Lo que no incluye

- Streaming y sincronización en la nube.
- Cuentas o perfiles.
- Archivos con DRM.
- Formatos distintos de MP3.
- Edición de etiquetas ID3 y letras sincronizadas.
- Android Auto y Apple CarPlay.
- Ajustes de ecualizador distintos para cada canción o cada par de auriculares.
