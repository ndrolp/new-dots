# Quickshell

La shell de escritorio sobre Hyprland: la barra, los paneles y lo que se dibuja sobre el fondo, y el panel de ajustes que los configura.

## Language

**Bar profile** (perfil de barra):
Una configuración con nombre de la barra (tamaños, estilo y qué contiene) que se asigna a un monitor. Describe solo la barra; lo que se dibuja en el escritorio y el tema quedan fuera.
_Avoid_: Perfil (a secas), layout, preset

**Bar position** (posición de la barra):
El borde de la pantalla en el que está la barra: arriba, abajo, izquierda o derecha. Forma parte del bar profile. En una barra lateral la zona izquierda es la de arriba y la derecha la de abajo, sea cual sea el lado. Los popups se abren siempre hacia el interior de la pantalla.
_Avoid_: Bar edge (los extremos de la barra son otra cosa), esquina, dock side

**Bar element** (elemento de barra):
Cualquier pieza que se coloca en la barra: Arch, workspaces, app actual, audio, batería, reloj, bandeja… Todos son del mismo tipo; no hay elementos "estructurales" frente a "de estado".
_Avoid_: Bar widget, status module, módulo

**Group** (grupo):
Un conjunto de bar elements contiguos de una misma zona que comparten un único fondo; dentro de una cápsula, que es el único fondo de sus bar elements, un grupo no lleva fondo y se distingue por un hueco mayor entre él y lo de al lado. Un grupo que ocupa toda la zona central es lo que antes se llamaba isla.
_Avoid_: Status island, isla, pill group

**Density preset** (preset de densidad):
Un atajo (compact, balanced, spacious) que rellena de una vez los tamaños de un bar profile. No forma parte del perfil: después de aplicarlo no queda rastro de cuál se usó.
_Avoid_: Densidad (como ajuste guardado)

**Desktop widget** (widget de escritorio):
Una pieza dibujada sobre el fondo de un monitor (media, calendario, tiempo, red, sistema, cava, batería, discos, world clock, notificaciones, reloj de fondo). Por defecto solo se mira; un desktop widget tiene controles solo si se decide para él, y entonces responde únicamente donde está su tarjeta y se ve (las ventanas lo tapan y no se trae al frente): el resto de la pantalla deja pasar los clics al escritorio. Se configura por monitor, fuera de los bar profiles; cada monitor elige también a qué distancia de sus bordes quedan todos sus desktop widgets (el reloj de fondo, algo más lejos). El de cava son solo las barras, sin tarjeta: se elige su ancho, alto, número de barras, color (blanco o un color del tema) y si lleva sombra, y las barras se desvanecen mientras no suena nada. Puede mostrar además, bajo las barras y alineados con su columna, la *media info* y el *track progress*; estos siguen visibles con la pista en pausa y solo se desvanecen cuando no hay reproductor o está parado. El ancho y el alto son siempre los de las barras; lo demás se añade debajo. La sombra, si la lleva, cubre todo el widget. Si suena algo sin reproductor solo hay barras, y sin duración conocida no hay progreso. El de red dibuja bajo las velocidades el último minuto de bajada (un área verde) y subida (una línea azul) en una misma escala, que entra por la derecha; las flechas llevan el color de su línea. El de media es el único con controles: anterior, reproducir/pausa y siguiente, una barra de progreso que se arrastra, y el scroll sobre él pasa de pista, una por gesto, como el bar element *media*; sin aleatorio ni repetición. Mientras suena llena lo que el título deja libre en su fila con las mismas barras en movimiento que el live element de *media*; un título largo se corta para dejar sitio al menos a seis.
_Avoid_: Widget (a secas, para cosas de la barra)

**Battery** (widget de batería):
El desktop widget que muestra la carga, si se está cargando o descargando, el tiempo hasta llenarse o vaciarse y el perfil de energía. Solo se mira. En una máquina sin batería no aparece.
_Avoid_: Power, batería (para el bar element)

**Disks** (widget de discos):
El desktop widget con una barra por disco: dónde está montado y cuánto ocupa de su total. Los discos se descubren solos; solo cuentan los dispositivos reales, y varios montajes de un mismo dispositivo son un solo disco. Solo se mira.
_Avoid_: Storage, almacenamiento, el disco del *System*

**World clock** (reloj mundial):
El desktop widget con la hora de otras zonas horarias, una fila por zona con su etiqueta, en el mismo formato de 12 o 24 h que el reloj de la barra, y «+1» o «−1» cuando esa zona ya está en otro día. Cada monitor tiene su propia lista de zonas. Solo se mira.
_Avoid_: Timezones, reloj (a secas), reloj de fondo

**Notifications** (widget de notificaciones):
El desktop widget con el número de notificaciones no leídas y las tres últimas, cada una solo con el icono de su app y su título, nunca el cuerpo. No aparece si no hay ninguna notificación. Do Not Disturb no le afecta. Solo se mira.
_Avoid_: Notification center, control center, toast

**Media info** (info de lo que suena):
Lo que el desktop widget de cava muestra de la pista que suena: carátula, icono de la app que la reproduce, título, artista, álbum y si está en pausa. Es solo para mirar: no tiene controles. Se activa todo junto.
_Avoid_: Now playing, media card (que es la del control center)

**Track progress** (progreso de la pista):
Cuánto se ha reproducido de la pista que suena, en el desktop widget de cava. Tiene tres estilos: *off*, *line* (una línea fina aparte de las barras) y *bars* (las barras se pintan en el color de progreso hasta el porcentaje exacto, aunque corte una barra por la mitad, y el resto conserva su color). El color de progreso se elige de la misma lista que el de las barras. Con el estilo *bars*, en pausa no se ve, porque las barras se desvanecen.
_Avoid_: Seek bar, barra de progreso (para el estilo *bars*)

**Wallpaper selector** (selector de fondos):
La vista a pantalla completa que se abre sobre el monitor enfocado para elegir el fondo de ese monitor. La lista de fondos dentro de los ajustes no es un wallpaper selector, sino parte de la sección Wallpapers del panel de ajustes.
_Avoid_: Wallpaper picker, carrusel

**Colorscheme wallpapers** (fondos de un colorscheme):
Los fondos elegidos para un colorscheme, uno o varios por orientación (horizontales y verticales); un mismo fondo puede ser de varios colorschemes. Al aplicar un colorscheme, el wallpaper selector y los fondos dinámicos pasan a ofrecer solo los suyos, y cada monitor recibe uno al azar, distinto del de los demás monitores mientras queden. Para una orientación sin fondos del colorscheme se usan los de siempre (Default). Un colorscheme preview no cambia los fondos. Pertenecen a la máquina, como los propios fondos.
_Avoid_: Theme wallpapers, fondos del tema, wallpaper pack

**System monitor**:
El bar element que muestra el uso de CPU y memoria. No confundir con el desktop widget *System*.
_Avoid_: System (para el elemento de la barra)

**Media** (elemento de media):
El bar element que muestra el título de lo que suena en el reproductor que sigue (el que suena, o si no el primero). Pulsarlo abre su popup; hacer scroll sobre él pasa a la pista siguiente (hacia abajo) o a la anterior (hacia arriba) de ese reproductor, con cualquier estilo de barra y también como live element. Como live element, mientras suena muestra además la carátula en miniatura, redondeada, y unas barras en movimiento: las de cava mientras cava funciona y, si no, un ecualizador sencillo que se para en pausa. Dentro de una cápsula su popup es una vista rica de unos 420 px: la carátula a la izquierda (unos 88 px, redondeada) con un brillo suave detrás, el título en grueso con el artista debajo, la barra de progreso (se puede arrastrar) con el tiempo transcurrido y el total, anterior, reproducir/pausa y siguiente, y «N more players»; sin aleatorio ni repetición. Un solo color sacado de la carátula (el más vivo de los que encuentra ColorQuantizer) tiñe la barra de progreso, el botón de reproducir y el brillo; sin carátula es el acento. El fondo de la cápsula sigue siendo el del perfil. Fuera de una cápsula el popup no cambia. Como mucho una pista por gesto: una muesca de la rueda o un deslizamiento del touchpad, por largo que sea y con su inercia, salta una sola pista. No confundir con la *media card* del control center ni con la *media info* del desktop widget de cava.
_Avoid_: Now playing, reproductor (para el elemento de la barra)

**Cava**:
El bar element que dibuja lo que suena por la audio output actual como barras de frecuencia que se mueven con lo que suena. Se oculta mientras no suena nada y vuelve a aparecer en cuanto hay sonido. No confundir con el bar element *audio*, que muestra y cambia el volumen.
_Avoid_: Visualizer, waveform, espectro

**App menu** (menú de la app):
El bar element que muestra en negrita el nombre de la app enfocada (el `Name` de su `.desktop`, o su appId si no tiene) y, al pulsarlo, abre como popup el menú de la app: las acciones de su `.desktop` (p. ej. «New Private Window» de Firefox), *New Window* y *Quit <App>*, que pide cerrar todas sus ventanas sin confirmar nada (las apps con trabajo sin guardar preguntan ellas). Si la app exporta su propio menú (GTK3 con `appmenu-gtk-module` y una barra de menús visible, en XWayland o en Wayland nativo; Electron y Java solo en XWayland), sus títulos (*File*, *Edit*, *View*…) van tras el nombre, y los que no caben pasan a un menú «»; si uno de ellos es *Window*, el de la shell pasa a llamarse *Hyprland*. Tras ellos va el título *Window*, cuyo menú actúa sobre la ventana enfocada: *Float*/*Tile*, *Fullscreen*, *Pin*, *Move to Workspace* ▸ 1–10 y *Close Window*. Cada título abre su propio popup. Sigue a la ventana enfocada como *CurrentApp*: solo en la barra del monitor enfocado y con una ventana enfocada en su workspace. Empieza desactivado. Sus menús salen de un único modelo (`components/AppMenuModel.js`). No es *CurrentApp*, que es otro bar element; un bar profile puede llevar uno, otro o los dos.
_Avoid_: Global menu, menubar, CurrentApp (para este elemento)

**App menu popover** (menú de la app en el cursor):
El menú de la app enfocada que SUPER+A abre en el cursor del ratón, en el monitor enfocado, como una sola lista: primero las entradas del menú con el nombre de la app y después cada uno de los demás menús del modelo como submenú, así que un menú que se añade al modelo aparece aquí sin más. Sus entradas hacen lo mismo que en el popup del *App menu*. Se cierra al perder el foco, con Escape o al elegir una entrada. Sin ventana enfocada abre el menú *Desktop*: *Unified Search*, *Settings Panel* y *Change Wallpaper*. No es un popup: no pertenece a ningún bar element.
_Avoid_: Context menu, right-click menu, Popup (para esto)

**Recording indicator** (indicador de grabación):
El bar element que aparece solo mientras se graba la pantalla y muestra cuánto tiempo lleva la grabación. Cuenta tanto la grabación de la propia shell (la que se inicia desde la captura de pantalla con `wf-recorder`) como cada *screen share*. Al pulsarlo se para la grabación de la propia shell, igual que la tecla para pararla; si solo comparten otras apps, dice cuáles son.
_Avoid_: REC, botón de grabación, screen recording (para el elemento de la barra)

**Privacy indicator** (indicador de privacidad):
El bar element que aparece solo mientras una app usa el micrófono o una cámara, con cualquier estilo de barra, y muestra el icono del micrófono, el de la cámara o los dos, en naranja; sin nada capturado no se ve. Se lee de PipeWire como los *screen shares*: una app usa un micrófono mientras uno de sus streams de grabación está enlazado a una fuente de audio (también una virtual, como la de un filtro de ruido), y una cámara mientras uno está enlazado a una fuente de vídeo que no es una pantalla del portal. La monitorización de nivel de la propia shell no cuenta: cava escucha la salida, un medidor de nivel solo monitoriza y nada que lea la propia shell (ni la captura interna de un filtro) cuenta como app. Compartir la pantalla no es suyo, sino del *recording indicator*. Al pulsarlo se abre su popup, que lista las apps que usan cada uno, bajo *Microphone* y *Camera*. Puede ser *live element* de la cápsula, activo mientras se captura algo; en los perfiles nuevos y los de antes va justo después del recording indicator (en su grupo si lo tiene y encendido si él lo está) y es live element a la derecha, así que de las pills hacia fuera van el recording indicator, el privacy indicator y el pomodoro.
_Avoid_: Indicador de micrófono, indicador de cámara, privacy dot

**Pomodoro**:
El bar element que muestra la cuenta atrás del pomodoro mientras hay uno empezado, corriendo (en verde) o en pausa (en el color de subtexto), con cualquier estilo de barra; sin pomodoro empezado no se ve. Al pulsarlo se abre el *clock popup* en su pestaña del pomodoro, bajo el reloj, desde la que se controla el pomodoro. Un pomodoro se empieza desde esa pestaña (también abriendo el popup con el reloj y eligiéndola); el reloj no muestra la cuenta atrás ni crece. Los perfiles nuevos y los de antes lo tienen justo después del reloj, en su grupo si lo tiene y encendido si el reloj lo está. Puede ser *live element* de la cápsula, activo mientras hay un pomodoro empezado (también en pausa), así que la cápsula plegada muestra su cuenta atrás junto a las pills y deja de mostrarla al cancelarlo o terminarlo; al pulsarlo, el popup se abre dentro de la cápsula. Como live element muestra un anillo diminuto del tiempo que queda de la fase, en el color de la fase, y el mm:ss. Dentro de la cápsula esa pestaña es la vista de anillo: un anillo del tiempo que queda de la fase en su color (rojo en el foco, verde en el descanso, del colorscheme), el mm:ss grande, el nombre de la fase y pausar/reanudar, saltar y parar; fuera de la cápsula, los controles de siempre. Un pomodoro tiene dos fases: el foco, de la duración elegida, y luego un descanso de 5 minutos que empieza solo; al acabar o saltar el descanso vuelve el foco sin empezar. En los perfiles nuevos y los de antes es live element a la derecha, después del recording indicator y del privacy indicator.
_Avoid_: Clock & pomodoro, temporizador (para el elemento de la barra)

**Screen share** (pantalla compartida):
Una pantalla que otra app (un navegador en una llamada, OBS…) lee por PipeWire a través del portal. Las cámaras no cuentan: las muestra el *privacy indicator*. No se puede parar desde la shell.
_Avoid_: screencast, stream (para esto)

**Keep-awake** (mantener despierto):
Mientras está activo, la sesión no pasa a inactiva: no se atenúa ni se apaga la pantalla ni se suspende. Se activa y desactiva desde el control center, desde el popup del bar element keep-awake o con el atajo ALT+SHIFT+I; solo el atajo muestra el OSD («Keep-awake on · 1 h», «Keep-awake on» o «Keep-awake off»). Ese bar element se muestra siempre (salvo como *live element* de la cápsula plegada, que solo se ve mientras está activo): una taza llena en verde mientras está activo y una taza vacía en el color de subtexto mientras no; al pulsarlo se abre su popup, con un interruptor para activarlo o desactivarlo y la elección de duración: *Until turned off* (hasta desactivarlo), 30 min, 1 h o 2 h. Hay una sola duración elegida, y activarlo desde cualquier sitio la usa; elegir otra mientras está activo reinicia la cuenta atrás desde ella, y elegir *Until turned off* la quita y lo deja activo. Mientras corre la cuenta atrás, el popup muestra el tiempo que queda; como *live element* de la cápsula, el bar element lo muestra también junto a la taza, en grueso y cambiando una vez por minuto («1h 12m», «42m» y «<1m» en el último minuto); con *Until turned off* solo muestra la taza, y con cualquier otro estilo de barra no muestra el tiempo. Al llegar a cero se desactiva solo y envía una notificación «Keep-awake ended»; desactivarlo a mano no envía ninguna. Siempre empieza desactivado y con *Until turned off* al arrancar la shell; la duración no se guarda.
_Avoid_: Caffeine, idle inhibitor (para la función), no dormir

**Do Not Disturb** (no molestar):
Mientras está activo, las notificaciones nuevas no se muestran como toast ni dentro de la cápsula: solo llegan al control center. Se activa y desactiva desde su tile del control center, entre otros sitios, y se guarda en `appearance.json`, fuera de cualquier bar profile. Activarlo o desactivarlo, desde cualquier sitio, es un cambio como el volumen: en el monitor enfocado la cápsula se expande un momento con «Do Not Disturb on» o «Do Not Disturb off», y con otro estilo de barra lo muestra el OSD. Leer el ajuste guardado al arrancar la shell no lo muestra.
_Avoid_: DND, modo silencio

**Night light** (luz nocturna):
Mientras está activa, los colores de la pantalla se vuelven más cálidos (los aplica `hyprsunset`). Se activa y desactiva desde el control center, donde un deslizador elige la temperatura (de 2500 K, la más cálida, a 6000 K, neutra), que cambia al momento si está activa. La temperatura se guarda en `appearance.json`; si está activa o no, no: solo cambia al pulsarla, nunca por horario, y empieza desactivada al arrancar la shell. Si falta `hyprsunset`, el control center dice por qué no se puede activar.
_Avoid_: Blue light filter, filtro de luz azul, modo noche, hyprsunset (para la función)

**Popup**:
La ventana pequeña que se despliega desde un bar element al pulsarlo (Bluetooth, red, batería, audio, media, control center…). Pertenece a ese bar element y se cierra al pulsarlo otra vez, al pulsar un bar element que no abre ningún popup o al pulsar fuera de él y de su barra; pulsar un hueco de la barra no lo cierra. Solo hay uno abierto a la vez en todos los monitores.
Con la barra opaca o con la docked bar un popup va **anclado** (attached): sale de la barra como si fuera parte de ella. Con la barra transparente va **en pestaña** (tabbed): sale de la pill del bar element que lo abre, o del fondo de su grupo si está en uno, como una pestaña que se abre en una hoja. Mientras está abierto, esa pill conserva sus esquinas redondeadas hacia el borde de la pantalla y pierde las de hacia el popup; el popup empieza justo en ella con un cuello tan ancho como la pill que se ensancha con dos uniones curvas hasta su cuerpo, y se despliega desde ella. Los dos llevan el color de la pill y, si la pill lleva borde (*element border* o *group border*), esa línea los rodea sin cruzar la unión. Si el popup cabe bajo la pill con sitio para sus uniones, lejos de sus extremos redondeados (un grupo ancho, por ejemplo), en lugar de eso **cuelga** de ella: conserva su propio ancho, centrado en el bar element y movido solo lo justo para quedar dentro de la pill, y se une a ella con dos curvas como un popup anclado a la barra; la pill conserva todas sus esquinas, y su línea solo se abre donde cuelga el popup. Si no cabe, sale de la pill como pestaña, al menos tan ancho como ella más sitio para sus uniones y esquinas, y la cubre entera. Con las pills transparentes, o cuando su bar element no se ve o lo abre una de varias partes (los títulos del app menu), va **flotante** (floating), separado de la barra. Con la capsule va **dentro** (inside) de ella.
_Avoid_: Menu, dropdown, status popup

**Clock popup** (popup del reloj):
El popup que abren tanto el reloj como el pomodoro. Tiene dos pestañas, el *month calendar* y el pomodoro, elegidas con un control segmentado arriba; se abre en la del elemento pulsado (el reloj en el calendario, el pomodoro en el pomodoro) y no recuerda la última. Con el popup abierto, pulsar el otro de los dos lo lleva a su pestaña sin cerrarlo, y pulsar el de la pestaña que se ve lo cierra. Mientras hay un pomodoro empezado, la pestaña del pomodoro lleva su cuenta atrás (en verde corriendo, en el color de subtexto en pausa). El popup toma la altura de la pestaña que muestra, y cambiar de pestaña no cambia el mes que se estaba mirando. Cambiar de pestaña con el popup abierto hace un fundido cruzado como el contenido de la cápsula: la pestaña que sale se desvanece y encoge a 0,95 mientras el popup se ajusta a la nueva (dentro de la cápsula, con el muelle de la cápsula), y la nueva no aparece de golpe sino que crece de 0,95 a 1 empezando a un tercio de ese movimiento, sin salirse nunca del popup. Al abrirlo en una pestaña, o con *Reduce motion*, el cambio es instantáneo. Dentro de la cápsula la pestaña del pomodoro es la vista de anillo; fuera, los controles de siempre.
_Avoid_: Pomodoro popup, popup del calendario

**Audio popup** (popup del audio):
El popup que abre el bar element de audio. Tiene dos pestañas, *Output* e *Input*, elegidas con un control segmentado arriba como en el clock popup, con el mismo fundido cruzado al cambiar; se abre siempre en *Output* y no recuerda la última. Cada pestaña lleva, de arriba abajo, el volumen de la audio output o input actual (de 0 a 100%, silenciada al pulsar su icono, y entonces «Muted» en gris), la lista de audio outputs o inputs para elegir la actual, y los app streams que suenan o graban, cada uno con su icono, su nombre, su volumen y su silencio; sin ninguno, «No apps playing» o «No apps recording». En *Input*, bajo el volumen, un medidor fino muestra en vivo lo que capta la audio input, solo mientras esa pestaña se ve y no está silenciada; silenciada, vacío y en gris. *Output* no tiene medidor. Elegir una audio output o input no cierra el popup; elegir una output o cambiar su volumen es un change event, como siempre; elegir una input o cambiar su volumen, no. No envía un app stream a otra output.
_Avoid_: Popup de volumen, mezclador, mixer

**Month calendar** (calendario del mes):
La cuadrícula de un mes en el clock popup: el mes y el año, las iniciales de los días y seis semanas fijas que empiezan el día que dice el idioma del sistema, con los días de los meses vecinos atenuados y hoy resaltado. Se cambia de mes con las flechas o la rueda, y pulsar el título vuelve al mes actual. Cada vez que se abre el popup muestra el mes actual. Solo se mira: los días no se pulsan y no hay eventos.
_Avoid_: Calendario (a secas, que es el desktop widget), calendar popup

**Bar style** (estilo de barra):
Cómo se ve la barra, elegido en el bar profile como un solo ajuste: opaca (una barra sólida a lo largo del borde), transparente (los bar elements flotan separados del borde), docked bar o capsule. No son interruptores que se combinan: cada perfil tiene exactamente un estilo.
_Avoid_: Modo de barra, slanted bar

**Docked bar** (barra acoplada):
La barra transparente cuyas zonas cuelgan del borde de la pantalla en el que está la barra, cada una con el contorno, el color y la opacidad de un popup anclado. Mientras un popup anclado está abierto, la zona de la que sale se ensancha para recibirlo. Con el bar border activo, cada zona lo lleva por su contorno.
_Avoid_: Barra inclinada, slanted bar

**Capsule** (cápsula):
Un estilo de barra, elegido en el bar profile como la docked bar, en el que la barra es una sola cápsula centrada arriba o abajo. En reposo muestra solo los bar elements que el perfil elige para ello (por defecto solo el reloj), más sus *live elements* mientras están activos (la batería, por ejemplo, solo mientras va con batería), junto a las pills de los workspaces. Se expande para mostrar en una fila todos los bar elements del perfil menos los live elements, en su orden y con sus grupos (un grupo se distingue por un hueco mayor entre él y lo de al lado, no por un fondo), al pasar el ratón, con SUPER+I o, solo en el monitor enfocado, un momento con cada *change event*, mostrando solo ese cambio en lugar del OSD. Las notificaciones nuevas no la expanden, salvo en un perfil con *Notifications in the capsule* (un ajuste del bar profile, solo para la cápsula y desactivado por defecto): entonces cada notificación nueva se muestra dentro de la cápsula del monitor enfocado, como un popup dentro de ella, en lugar de como toast, con la misma tarjeta que el toast (sus acciones y su respuesta en línea funcionan, y una crítica se queda hasta descartarla); se ve la más reciente con «+N» de las que esperan, y cada una dura lo que un toast antes de dar paso a la siguiente. Do Not Disturb las suprime igual que a los toasts. Mientras hay un popup o panel dentro de la cápsula, o la cápsula está oculta por pantalla completa, son toasts, y las que esperaban pasan a toasts. Flota separada del borde con el fondo y la opacidad del perfil y una sombra suave, siempre; el bar border no la rodea. Es el único fondo de sus bar elements: dentro de ella no llevan pill propia ni fondo de grupo, como en la docked bar; al pasar el ratón sobre uno se resalta. Los workspaces no van en la fila de bar elements: van dentro de la cápsula, pasada esa fila (debajo de ella si la cápsula está arriba, encima si está abajo), como pills pequeñas sin número, una por workspace del monitor, la activa más larga y resaltada, una que pide atención en rojo, una con ventanas tenue y una vacía más tenue aún. Las pills se ven siempre. Expandida, las pills crecen hasta ser pequeñas fichas con el número del workspace (o su glifo, si el bar element de workspaces los usa), con los mismos colores, que se pueden pulsar, también las de los vacíos; al plegarse vuelven a ser pills. Expandida también es algo más opaca y su sombra algo mayor, y el reloj muestra la fecha, más tenue, delante de la hora («Thu 26 Nov · 14:32», o «Thu 26 Nov · 2:32 PM» con la opción de 12 horas del reloj, apagada por defecto); en reposo, solo la hora, sin icono. Desplazar la rueda o el touchpad sobre las pills, igual que sobre el bar element de workspaces, va al workspace siguiente (hacia abajo) o anterior (hacia arriba) de los que muestra ese monitor, también a uno vacío, sin dar la vuelta en los extremos; un gesto del touchpad mueve como mucho uno y cada paso de la rueda, uno. Al pulsar un bar element que abre un popup, ese popup se muestra **dentro** de la cápsula, bajo la fila de bar elements; como una dynamic island, la fila vuelve entonces en el acto a sus bar elements en reposo, aunque el ratón siga encima (también si estaba expandida con SUPER+I, o si el popup se abrió desde una glance card o sustituye a otro), y la cápsula se ajusta al popup y a esa fila, sin espacio de sobra: el popup tiene su propio ancho, nunca menos que la cápsula. Si con el popup abierto la fila se vuelve a expandir al pasar el ratón (ver abajo), el popup se ensancha 40 px, con el mismo movimiento que la cápsula, o hasta llenar la cápsula si su fila expandida es más ancha aún, y vuelve a su ancho cuando la fila se pliega; su contenido se estira con él y lo que tiene tamaño fijo queda centrado. Lo mismo vale para la tarjeta de una notificación dentro de la cápsula. Los paneles grandes que se abren dentro de ella en lugar de a pantalla completa (ver abajo) y el settings panel conservan su propio tamaño. El ratón quieto sobre la fila no la vuelve a expandir: solo después de salir de ella (bajando al popup o fuera de la cápsula) y volver, pasar el ratón por la fila la expande otra vez para pulsar otro, que lo cambia. SUPER+N y SUPER+C abren así el control center en un monitor con cápsula, y el selector de fondos, el lanzador de aplicaciones, la búsqueda unificada, el portapapeles, la quick search, el selector de colorscheme, el power menu y el selector de audio output se abren dentro de ella en lugar de a pantalla completa; abrir uno desde otro que ya está dentro (el power menu desde el control center, por ejemplo) lo sustituye ahí. En el selector de fondos cada fondo por el que pasa se ve ya en el escritorio, Enter lo deja y Esc vuelve al de antes; en el selector de colorscheme cada colorscheme por el que pasa se ve ya como colorscheme preview, también en la propia cápsula, Enter lo aplica y cerrarlo de cualquier otra forma vuelve al activo. El power menu se ve como una sola fila con sus cinco acciones. Con un popup dentro la cápsula crece hasta su tamaño y los cambios de volumen o brillo no la interrumpen. Reserva en la pantalla su alto en reposo, incluidos sus live elements mientras se muestran; expandida, se pone sobre las ventanas. Mientras el workspace enfocado de su monitor tiene una ventana a pantalla completa de verdad (la *fullscreen* de Hyprland, no una maximizada), la cápsula de ese monitor se oculta, siempre y sin ajuste: no se ve, no recibe clics ni SUPER+I, conserva el espacio reservado, cierra el popup que tuviera dentro, y los cambios de ese monitor se muestran en el OSD. Vuelve al salir la ventana de pantalla completa o al cambiar de workspace. Los demás estilos de barra no se ocultan. Usa los bar elements del perfil: un monitor tiene una barra o una cápsula, nunca las dos. Se mueve con muelles: al crecer (al expandirse, al abrir un popup dentro, de un popup a otro más grande, con un change event o una notificación) se pasa un poco y se asienta en unos 350 ms; al encogerse va algo más rápido y sin rebote. En reposo es una píldora; alrededor de un popup sus esquinas bajan a las de un rectángulo redondeado, y vuelven. Su contenido hace un fundido cruzado con una ligera escala: el que sale se desvanece y encoge a 0,95, y el que entra crece de 0,95 a 1 empezando a un tercio del movimiento de la forma. Al expandirse, sus bar elements entran uno tras otro desde el centro hacia fuera; al plegarse salen todos a la vez. Los demás estilos de barra y los popups fuera de una cápsula se mueven como siempre; con *Reduce motion* todo es instantáneo.
_Avoid_: Pill (que es el fondo de un bar element), isla, notch, dynamic island

**Capsule glance** (vista rápida):
Lo que la cápsula muestra bajo su fila de bar elements cuando se expande al pasar el ratón o con SUPER+I: una fila de *glance cards*, siempre media, batería y Wi-Fi en ese orden y sin ajuste. Media muestra la carátula pequeña, el título sobre el artista y reproducir/pausa, teñida con el color de la carátula; batería, un anillo con el nivel, el porcentaje y el tiempo que queda con la batería («3 h 20 m left»), el que falta para llenarse mientras carga («1 h 10 m to full»), «Plugged in» si un límite de carga la retiene, o «Full»; Wi-Fi, un anillo con la señal y el nombre de la red, o «Ethernet», o «Offline». Una tarjeta sin nada que mostrar (sin reproductor, sin batería) no está, y sin ninguna no hay vista rápida. Pulsar una tarjeta abre el popup de su bar element dentro de la cápsula, en su lugar; reproducir/pausa solo reproduce o pausa, y hacer scroll sobre la de media cambia de pista como sobre el elemento de media. Mientras una tarjeta se ve, su bar element (media, batería o red) no está en la fila expandida ni, si es un live element (media o batería), junto a las pills. Entra justo después de la fila, sus tarjetas una tras otra de izquierda a derecha, y al plegarse sale con todo a la vez. No aparece con un *change event* ni mientras hay un popup dentro de la cápsula, y la cápsula sigue expandida mientras el ratón está sobre cualquier parte de ella, tarjetas incluidas.
_Avoid_: Popup (que pertenece a un bar element), resumen, dashboard

**Live element** (elemento en vivo):
Un bar element que en la cápsula se muestra junto a las pills de los workspaces, a la izquierda o a la derecha según elija el bar profile para cada uno, en lugar de en la fila de bar elements. Plegada, solo se ve mientras está activo; expandida, cuando se vería con cualquier otro estilo de barra; y sigue ahí mientras la cápsula muestra un cambio. Es el mismo bar element, con la letra más pequeña: conserva lo que hace al pulsarlo, sin pill propia como todo bar element dentro de la cápsula, y queda fuera de cualquier grupo. Pasar el ratón por encima de un live element no expande la cápsula, así que pulsarlo con la cápsula en reposo abre su popup dentro de ella directamente, sin pasar por la fila expandida, y pulsarlo otra vez lo cierra; el recording indicator, que no tiene popup, hace lo de siempre (parar la grabación o mostrar quién comparte la pantalla). Varios en el mismo lado van en el orden del perfil. Qué cuenta como activo lo decide cada bar element (grabando, sonando, keep-awake activo, pomodoro empezado aunque esté en pausa, micrófono o cámara en uso, batería sin cargar: desenchufado; sin batería nunca), y solo esos pueden ser live elements; para cada uno el perfil elige si en la cápsula plegada está oculto, se muestra en la fila, es live element a un lado o es live element en la fila (*Live in row*: en la fila de bar elements, con su tamaño normal, y plegada solo mientras está activo; la batería, por ejemplo, solo con batería), nunca dos cosas a la vez. Cualquier bar element (menos los workspaces), pueda ser live element o no, puede además ir *On battery*: en la fila de la cápsula plegada solo mientras va con batería (desenchufado; sin batería nunca), y expandida como cualquier otro. Por defecto la media es live element a la izquierda, el recording indicator, el privacy indicator, la batería y el pomodoro a la derecha (de las pills hacia fuera, en el orden del perfil) y keep-awake está oculto; un perfil guardado conserva sus lugares (la batería sigue donde la tenía). Es un comportamiento de la cápsula, no otro tipo de bar element: con cualquier otro estilo de barra es un bar element más.
_Avoid_: Live activity, capsule element, elemento de cápsula

**Change event** (evento de cambio):
Algo que cambia y se muestra un momento solo en el monitor enfocado: en su cápsula, expandida y mostrando solo ese cambio, o en el OSD con cualquier otro estilo de barra. Son: volumen, brillo, Bloq Mayús, audio output, bar profile, keep-awake (solo con su atajo), Do Not Disturb, conexión Bluetooth y energía. Conectar o desconectar un dispositivo muestra su nombre y «Connected» (con su batería si la informa, «WH-1000XM4 · Connected · 80%») o «Disconnected»; los dispositivos que ya estaban conectados al arrancar la shell no lo muestran. La energía: al enchufar o desenchufar el cargador, «Charging · 64%» u «On battery · 64%», y al llegar la batería al 15% descargándose, también al desenchufar con un 15% o menos (en lugar de «On battery»), «Battery low · 15%» una sola vez, que vuelve a mostrarse solo después de haber estado por encima o enchufada, como la notificación de batería baja (que sigue enviándose). Sin batería no se muestran los de energía, y al arrancar la shell no se muestra ninguno: lo primero que lee es cómo ya estaba. En la cápsula, volumen y brillo se ven como un icono, una barra ancha (unos 200px) llena hasta el nivel y el porcentaje; el icono cambia de glifo con el nivel (bajo, medio, alto) y rebota levemente con cada cambio, y el volumen silenciado muestra el altavoz tachado y la barra vacía en gris. Energía y Bluetooth se ven como una *ring card* (tarjeta con anillo, no una tarjeta de la *capsule glance*): el icono, una línea de texto y un pequeño anillo con el nivel de batería (la del propio dispositivo en Bluetooth, si la informa). Los demás se ven como en el OSD. Cuánto dura cada uno no cambia, ni el OSD de los demás estilos de barra.
_Avoid_: Notificación (que es otra cosa), aviso, OSD event

**Bar border** (borde de la barra):
Un ajuste del perfil de barra que dibuja una línea fina en el color de borde del colorscheme por la propia barra: con la barra opaca, a lo largo del borde que da al escritorio; con la docked bar, por el contorno de cada zona, salvo por el lado pegado al borde de la pantalla. Un popup anclado continúa esa línea por su contorno, sin línea donde se une a la barra. Con cualquier otra barra transparente no dibuja nada; un popup flotante tiene siempre su propio borde.
_Avoid_: Transparent bar border, borde transparente

**Edge margin** (margen al borde):
Un ajuste del perfil de barra: la distancia entre una barra que flota (la transparente o la cápsula) y el borde de la pantalla en el que está. Con la barra opaca o la docked bar no existe: van pegadas al borde.
_Avoid_: Transparent bar margin, top margin

**Element border** (borde de los elementos):
Un ajuste del perfil de barra que dibuja la misma línea alrededor de la pill de cada bar element que no está en un grupo, con cualquier estilo de barra.
_Avoid_: Pill border

**Group border** (borde de los grupos):
Un ajuste del perfil de barra que dibuja la misma línea alrededor del fondo compartido de cada grupo, con cualquier estilo de barra.

**Icon theme** (tema de iconos):
El conjunto de iconos de aplicaciones y de la bandeja que usa el escritorio (hoy Papirus-Dark). Lo decide GTK y Quickshell lo sigue; es el mismo para todos los temas de color y no cambia al cambiar de tema.
_Avoid_: Tema (a secas), que en este proyecto es el *colorscheme* (ver GLOSSARY-MAP)

**Colorscheme selector** (selector de colorscheme):
El panel a pantalla completa (o dentro de la cápsula) que lista los colorschemes en un deslizador vertical, el resaltado en el centro y los demás más tenues y pequeños cuanto más lejos están; a su derecha se ve uno de los *colorscheme wallpapers* del resaltado, fundiéndose en oscuro hacia la lista (sin ellos, solo oscuro). Hace un *colorscheme preview* del que está resaltado y lo aplica al pulsar Enter. Al cerrarlo sin aplicar se vuelve al colorscheme activo.
_Avoid_: Theme selector, theme picker, selector de temas

**Control center** (centro de control):
El popup del bar element *control center* (la campana con el contador de no leídas) que reúne, como la cortina de Android, los tiles y deslizadores y las notificaciones. Tiene dos etapas: **collapsed** y **expanded**. SUPER+N lo abre collapsed y SUPER+C expanded, en la barra del monitor enfocado; si esa barra no tiene el bar element, se abre en el extremo derecho de la barra, que en una barra lateral es el de abajo, donde queda la zona derecha. Con el plugin *Control center* desactivado solo muestra las notificaciones.
_Avoid_: Notification center, notification panel, shade, cortina, control panel, quick settings, panel de control

**Collapsed control center** (control center plegado):
La etapa con la que se abre el control center por defecto: una fila con los seis primeros tiles visibles y, debajo, las notificaciones.
_Avoid_: Modo compacto, mini

**Expanded control center** (control center desplegado):
La etapa en la que todos los tiles visibles, los deslizadores (volumen, brillo, temperatura) y los datos del sistema ocupan el lugar de las notificaciones. Se llega desde el collapsed con el chevron o arrastrando el asa, y plegarlo devuelve las notificaciones.
_Avoid_: Quick settings, página de ajustes

**Tile**:
Un conmutador o acción del control center (Wi-Fi, Bluetooth, no molestar, micrófono, keep-awake, night light, audio output…). Hay una sola lista ordenada de tiles para toda la shell, guardada en `appearance.json` y editada en la sección *Control center* del settings panel: cada tile se puede ocultar y mover, y los seis primeros visibles forman la fila del collapsed control center.
_Avoid_: Toggle, botón rápido, quick setting

**Notification card** (tarjeta de notificación):
Cómo se muestra una notificación en el control center: icono o imagen de la app, título, cuerpo (desplegable con su chevron) y botones de acción. Pulsarla ejecuta su acción por defecto, la quita y cierra el control center; deslizarla de lado la descarta. Las de una misma app se apilan: se ve la más reciente con «+N more», y al pulsar la pila se despliega.
_Avoid_: Entrada, item, toast (que es la notificación que aparece sola en pantalla)

**Toast**:
Una notificación nueva que aparece sola en pantalla, fuera del control center, en el área que la barra deja libre, como una *new notification card*: sus acciones y su respuesta en línea funcionan, y una crítica se queda hasta descartarla; las demás duran lo que pide su app, o 5 s. Así es siempre, también con *Notifications in the capsule* desactivado. Do Not Disturb las suprime. La notificación sigue en el control center.
_Avoid_: Popup de notificación, banner, notification card (que es la del control center)

**Failed reload notice** (aviso de recarga fallida):
La notificación crítica que muestra la shell cuando la recarga en vivo de Quickshell falla (por ejemplo, un merge que la adelanta y deja un tipo QML sin encontrar): dice que no pudo cargar la configuración, que sigue funcionando con la anterior, y la primera línea del error. Un nuevo fallo la sustituye en lugar de añadir otra, y la siguiente recarga correcta la retira.
_Avoid_: Reload popup (el aviso propio de Quickshell, apagado con `QS_NO_RELOAD_POPUP=1` en start.sh para no repetirlo), error de configuración

**New notification card** (tarjeta de notificación nueva):
La tarjeta con la que se muestra una notificación nueva, la misma como *toast* o dentro de la cápsula: icono o imagen, app, título y cuerpo, sus botones de acción, la respuesta en línea si su app la pide, una línea al pie con lo que le queda y, en la cápsula, «+N» de las que esperan. Pulsarla ejecuta su acción por defecto; × solo la quita de la pantalla.
_Avoid_: Toast card (sirve también dentro de la cápsula), notification card (que es la del control center)

**Ongoing notification** (notificación en curso):
Una notificación con la marca `resident`, o la tarjeta de media mientras algo suena, que va fijada arriba del todo en el control center y que *Clear all* no quita.
_Avoid_: Persistente, sticky, pinned

**Keybind cheatsheet** (chuleta de atajos):
El panel que lista todos los atajos de teclado de Hyprland con su descripción, agrupados por modificadores (`SUPER + SHIFT`, `ALT`…) y filtrables por tecla o descripción. Los lee de `hyprctl binds -j` cada vez que se abre, así que nunca se queda desfasado. Se abre por IPC (`keybinds toggle`) o desde la búsqueda unificada.
_Avoid_: Keymap, lista de atajos, ayuda de teclado

**Audio output** (salida de audio):
Un destino al que se puede enviar el sonido del sistema: auriculares, altavoces, un monitor por HDMI/DisplayPort, unos cascos inalámbricos… Se nombra por su apodo corto (el monitor conectado, el modelo de los cascos), no por la descripción larga de la tarjeta de sonido; el puerto (HDMI / DisplayPort 1, Analog Stereo) es información secundaria.
_Avoid_: Sink, dispositivo, device

**Audio input** (entrada de audio):
Una fuente de la que el sistema graba el sonido: el micrófono del portátil, uno USB, el de unos cascos, o una virtual como la de un filtro de ruido. Se nombra como una audio output, por su apodo corto y no por la descripción larga de la tarjeta de sonido. El tile del control center que la silencia se sigue llamando *Mic*.
_Avoid_: Source, mic (para el dispositivo), dispositivo, device

**App stream** (stream de app):
El sonido que una app reproduce o graba, contado una sola vez por app aunque abra varios (Firefox con tres pestañas sonando es un solo app stream). Solo existe mientras está enlazado a una audio output o a una audio input; un reproductor en pausa con su stream parado no cuenta, ni nada que lea la propia shell (cava, el medidor de la audio input). Su volumen y su silencio son suyos y no cambian los de la audio output o input.
_Avoid_: Sink input, source output, client, canal

**Settings panel** (panel de ajustes):
La ventana que se abre desde la shell para editar toda su configuración, dividida en secciones. Al abrirse, o al pasar a la barra de otro monitor, edita el bar profile que dibuja esa barra, salvo que el perfil editado tenga cambios sin guardar: entonces sigue con él. No es un popup: no pertenece a ningún bar element. En un monitor con cápsula se abre dentro de ella, como el lanzador o el portapapeles; con cualquier otro estilo de barra se abre centrada en la pantalla. Su búsqueda encuentra secciones y ajustes sueltos por su nombre (solo los que el estilo de barra del perfil editado usa); cada ajuste encontrado aparece bajo su sección en la barra lateral, y al elegirlo se abre la sección, se desplaza hasta él y se resalta un momento.
_Avoid_: Config panel, settings window, preferencias

**Section** (sección):
Cada una de las áreas del settings panel (Bar, Notifications, Displays, Wallpapers…), elegida en su barra lateral. Muestra los ajustes de una sola área.
_Avoid_: Página, pestaña, tab

**Lock screen** (pantalla de bloqueo):
Lo que cubre todos los monitores mientras la sesión está bloqueada: el tema, el reloj y la fecha sobre el fondo de pantalla del monitor, desenfocado, en cada monitor, y el campo de contraseña solo en el monitor enfocado. Al bloquear, el fondo se desenfoca y el reloj sube a su sitio; con la contraseña correcta hace lo mismo al revés antes de desbloquear, y una contraseña incorrecta sacude el campo. La dibuja la shell; `hyprlock` queda solo como bloqueo de emergencia (`SUPER+CTRL+ALT+L`) por si la shell falla.
_Avoid_: Lockscreen, hyprlock (para la de la shell), pantalla de login

**Unified search** (búsqueda unificada):
El panel a pantalla completa con un solo campo de texto que busca a la vez en aplicaciones, marcadores, portapapeles y ventanas, y ofrece acciones (buscar en la web, ejecutar en Kitty, ir a un workspace). No es un popup: no pertenece a ningún bar element.
_Avoid_: Launcher, quick search (que es otro panel)

**Quick search** (búsqueda rápida):
El panel con un campo de texto sobre una cuadrícula de marcadores: muestra como mucho dos filas, las de los primeros marcadores en el orden de los ajustes, y no se desplaza: los demás solo aparecen al escribir, que filtra los marcadores (también como mucho dos filas, en ese orden). Enter abre el resaltado y, si ninguno coincide, busca el texto en la web. Solo busca en marcadores; la unified search es otro panel.
_Avoid_: Bookmarks panel, panel de marcadores, launcher

**Power menu** (menú de energía):
El panel con las acciones de la sesión y del equipo: bloquear, suspender, cerrar sesión, reiniciar y apagar. Reiniciar y apagar piden confirmación pulsándolas otra vez.
_Avoid_: Login menu, session menu, logout menu

**Monitor setup** (configuración de monitores):
Cómo se colocan los monitores de una combinación concreta de monitores conectados: cuáles están encendidos y, en cada uno, su posición, resolución, frecuencia de refresco, escala, rotación y si replica a otro. Una combinación se reconoce por qué monitores hay, no por el puerto en el que están, y con la tapa cerrada la pantalla del portátil no cuenta. Describe solo los monitores: el bar profile, los workspaces y los desktop widgets siguen siendo de cada monitor. Pertenece a la máquina, no al repo. Solo se recuerda cuando se elige o se cambia algo.
_Avoid_: Perfil (a secas), monitor profile, display profile, layout

**Quick switch** (cambio rápido):
El panel pequeño que abre SUPER+P para elegir entre *Extend*, *Mirror* y *<monitor> only*. Lo que se elige se recuerda como la monitor setup de esa combinación. No es un popup ni el settings panel.
_Avoid_: Display menu, projector menu

**Displays** (pantallas):
La section del settings panel donde se colocan los monitores arrastrándolos, se elige la resolución, la frecuencia, la escala y la rotación de cada uno, se ven sus ajustes de barra y workspaces, y se listan las monitor setups guardadas. Cualquier cambio pasa por *Keep or Revert*.
_Avoid_: Monitors, pantalla (a secas)

**Identify** (identificar):
El botón de *Displays* que muestra un momento en cada monitor su número, el mismo que tiene en la lista.

**Automatic setup** (configuración automática):
Lo que usan los monitores cuando no hay una monitor setup que aplicar: todos encendidos, extendidos hacia la derecha, a su resolución más alta y su frecuencia más alta. También la usa un solo monitor si su modo guardado ya no existe, y toda la combinación si su monitor setup dejaría todas las pantallas apagadas o no se puede leer.
_Avoid_: Modo por defecto, fallback

**Keep or Revert** (mantener o revertir):
La cuenta atrás de 15 segundos tras cualquier cambio de monitores, con una tarjeta en todos los monitores encendidos. *Keep* (`Enter`) lo guarda y *Revert* (`Esc`) lo deshace; sin respuesta se deshace solo. Hyprland también lo deshace por su cuenta poco después si la shell ya no está, así que un cambio de prueba nunca cuenta como guardado.
_Avoid_: Diálogo de confirmación, popup

**Monitor toast** (aviso de monitores):
La tarjeta que aparece en el monitor enfocado y se va sola a los 20 segundos: al conectar una combinación desconocida, con las opciones del *quick switch* y *Arrange…*, o cuando algo falla con los monitores o sus configuraciones guardadas. No es una notification card y no queda en el historial.
_Avoid_: Notificación, popup

**Workspace overview** (vista de workspaces):
La vista a pantalla completa que se abre con SUPER+TAB sobre el monitor enfocado, atenuando el escritorio, y muestra los workspaces de todos los monitores, agrupados por monitor y sin repetir ninguno, cada uno como una miniatura con sus ventanas en su sitio. Arrastrar una ventana a otro workspace la mueve allí sin seguirla y la vista sigue abierta; soltarla en la casilla vacía tras el último workspace de un monitor crea uno nuevo. Pulsar una ventana la enfoca y pulsar un workspace cambia a él, y las dos cosas cierran la vista. No es un popup. No es el *window switcher*.
_Avoid_: Expose, overview (a secas), desktop overview, escritorio (para un workspace), app (para una ventana)

**Web app** (aplicación web):
Un sitio web que se abre en su propia ventana de Chrome, sin pestañas ni barra de direcciones, y aparece como una app más: con su nombre y su icono, en la búsqueda unificada y en las barras. Usa el perfil normal de Chrome, así que comparte las sesiones iniciadas. Se reconoce por su URL exacta: dos web apps del mismo sitio con distinta URL son distintas. Pertenece a la máquina, no al repo. No es un PWA instalado ni un marcador.
_Avoid_: PWA, shortcut, acceso directo, bookmark (que es otra cosa en la unified search)

**Web app maker** (creador de web apps):
El panel pequeño que abre SUPER+SHIFT+W en el centro del monitor enfocado para crear una web app a partir de una URL —con el nombre del título de la página y el icono del sitio, ambos editables— y para listar y borrar las web apps que ya creó. Solo ve las web apps que creó él. No es un popup.
_Avoid_: Webapp manager, PWA installer

**Query mode** (modo de búsqueda):
Lo que pide el carácter con el que empieza la búsqueda en la unified search: `>` comandos, `?` web, `@` ventanas, `=` calculadora, `:` emoji. Sin prefijo se busca en todo.
_Avoid_: Prefijo (para el modo en sí), filtro

**Calculator** (calculadora):
El resultado de la unified search que da la respuesta de `qalc`. Sale el primero cuando la búsqueda parece una cuenta o una conversión de unidades (`2*(3+4)`, `5 km to mi`, `20% of 80`), y siempre tras `=`. Enter copia la respuesta.
_Avoid_: Calc, qalc (para el resultado)

**Emoji picker** (selector de emoji):
El modo de la unified search que empieza con `:`: lista los emoji cuyo nombre o shortcode empieza por lo escrito (`:fire`), y `:` solo lista los más usados. Enter copia el emoji. La lista de emoji va con la shell; nunca se descarga. `unified-search emoji` abre la búsqueda con `:` ya escrito.
_Avoid_: Emoji search, emoji panel (no es un panel aparte)

**Reduce motion** (reducir movimiento):
El ajuste global de la sección Motion del settings panel que hace instantáneas las animaciones de la shell: los cambios ocurren igual, pero sin transición. No forma parte de ningún bar profile y se aplica en cuanto se activa.
_Avoid_: Disable animations, sin animaciones, modo rápido

**Windows** (ventanas):
La sección del settings panel que edita cómo dibuja Hyprland las ventanas: los huecos, el grosor del borde, las esquinas, el desenfoque, la transparencia y la sombra. Sus ajustes son globales (no forman parte de ningún bar profile y valen igual en todos los monitores), pertenecen a la máquina como el active colorscheme, y se aplican en cuanto se cambian, sin guardar. Apagar el desenfoque solo lo quita de las ventanas; la intensidad del desenfoque es la de todo el escritorio, también detrás de la barra y los popups. Los colores del borde no están aquí: son del colorscheme, y la transparencia de kitty tampoco: es la terminal transparency.
_Avoid_: Appearance, Hyprland settings, decoration

**Printer** (impresora):
Una impresora añadida: una a la que se puede mandar a imprimir. Puede estar en la red o por USB.
_Avoid_: Cola, queue, device, dispositivo

**Discovered printer** (impresora encontrada):
Una impresora que se ve en la red o por USB pero que todavía no se ha añadido, así que aún no se puede imprimir en ella. Al añadirla pasa a ser una *printer*.
_Avoid_: Impresora disponible, device

**Scanner** (escáner):
Cualquier escáner que se ve ahora mismo en la red o por USB. No se añade: si se ve, se puede usar.
_Avoid_: Device, dispositivo

**Print job** (trabajo de impresión):
Un documento mandado a una printer que espera o se está imprimiendo. Se puede cancelar.
_Avoid_: Job (a secas), tarea

**Printers panel** (panel de impresoras):
El panel que lista las printers, las discovered printers y los scanners, y desde el que se añaden, quitan y eligen por defecto las printers, se ven y cancelan sus print jobs y se escanea. Lleva el nombre de las impresoras aunque también maneja escáneres. No es un popup.
_Avoid_: Printer manager, device manager, panel de dispositivos

**Android device** (dispositivo Android):
Un teléfono o tablet Android que adb ve ahora mismo, por USB o por la red. Uno conectado por USB y por la red a la vez es un solo Android device.
_Avoid_: Phone, teléfono, ADB device, adb target

**Known device** (dispositivo conocido):
Un Android device al que esta máquina ya se ha conectado por la red, recordado con su nombre y su última dirección aunque ahora no se vea. *Forget* (olvidar) lo quita de la lista, pero el teléfono conserva el emparejamiento: eso se revoca en el propio teléfono. *Disconnect* (desconectar) corta la conexión y lo deja como known device. Pertenece a la máquina, no al repo.
_Avoid_: Saved device, paired device, favorito

**Wireless debugging** (depuración inalámbrica):
El interruptor de las opciones de desarrollador del teléfono que le deja aceptar conexiones de adb por la red. Se activa en el teléfono, nunca desde la shell, y al activarlo de nuevo el teléfono cambia de puerto.
_Avoid_: Wireless ADB, ADB over Wi-Fi (para el interruptor)

**Android devices panel** (panel de dispositivos Android):
El panel que abre SUPER+SHIFT+A en el centro del monitor enfocado para ver los Android devices y los known devices y para emparejar, conectar y desconectar por la red: con un código QR, con el código de emparejamiento del teléfono o desde uno conectado por USB. Cada dispositivo sale una sola vez: conectado (por USB, por la red o por los dos), *available* (disponible: se ve en la red con wireless debugging activo, pero no está conectado; puede no estar emparejado con esta máquina) o *not seen* (un known device que ahora no se ve). Solo maneja conexiones; no hace nada con el teléfono. No es un popup.
_Avoid_: ADB panel, wireless debugging panel, device manager
