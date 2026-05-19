

#set document(
  title: "Práctica 3: MITM y Suplantación",
  author: (""),
)

#set page(
  paper: "a4",
  margin: (top: 2.5cm, bottom: 2.5cm, left: 2.5cm, right: 2.5cm),
  numbering: "1",
  number-align: center,
  header: context {
    if counter(page).get().first() > 1 [
      #set text(size: 9pt, fill: rgb("#888888"))
      #grid(
        columns: (1fr, 1fr),
        align: (left, right),
        [Técnicas de Hacking — Práctica 3], [MITM y Suplantación],
      )
      #line(length: 100%, stroke: 0.4pt + rgb("#cccccc"))
    ]
  },
  footer: context {
    if counter(page).get().first() > 1 [
      #line(length: 100%, stroke: 0.4pt + rgb("#cccccc"))
      #set text(size: 9pt, fill: rgb("#888888"))
      #grid(
        columns: (1fr, 1fr),
        align: (left, right),
        [Universidad Europea de Madrid],
        [Página #counter(page).display() de #context counter(page).final().first()],
      )
    ]
  },
)

#set text(font: "New Computer Modern", size: 11pt, lang: "es")
#set par(justify: true, leading: 0.7em)
#set heading(numbering: "1.1.")

#show heading.where(level: 1): it => {
  v(1em)
  block(
    width: 100%,
    below: 0.8em,
    [
      #set text(size: 14pt, weight: "bold", fill: rgb("#1a1a2e"))
      #it
      #v(-0.3em)
      #line(length: 100%, stroke: 1.5pt + rgb("#b80000"))
    ],
  )
}

#show heading.where(level: 2): it => {
  v(0.6em)
  block(
    below: 0.5em,
    [
      #set text(size: 12pt, weight: "bold", fill: rgb("#333333"))
      #it
    ],
  )
}

#show heading.where(level: 3): it => {
  v(0.4em)
  block(
    below: 0.4em,
    [
      #set text(size: 11pt, weight: "bold", fill: rgb("#555555"))
      #it
    ],
  )
}

// Estilo para bloques de código
#show raw.where(block: true): it => {
  block(
    width: 100%,
    fill: rgb("#f5f5f5"),
    stroke: 0.5pt + rgb("#dddddd"),
    radius: 4pt,
    inset: 10pt,
    [
      #set text(font: "DejaVu Sans Mono", size: 9pt)
      #it
    ],
  )
}

#show raw.where(block: false): it => {
  box(
    fill: rgb("#f0f0f0"),
    outset: (x: 2pt, y: 2pt),
    radius: 2pt,
    [
      #set text(font: "DejaVu Sans Mono", size: 9.5pt)
      #it
    ],
  )
}


#page(numbering: none, header: none, footer: none)[
  #v(2fr)
  #align(center)[
    #text(size: 13pt, tracking: 2pt, fill: rgb("#888888"), upper[Técnicas de Hacking])
    #v(0.5em)
    #line(length: 40%, stroke: 1pt + rgb("#b80000"))
    #v(0.5em)
    #text(size: 26pt, weight: "bold", fill: rgb("#1a1a2e"))[Práctica 3]
    #v(0.2em)
    #text(size: 18pt, fill: rgb("#333333"))[MITM y Suplantación]
    #v(1.5em)
    #text(size: 11pt, fill: rgb("#666666"))[
      Detección de envenenamiento ARP y anomalías DNS
    ]
    #v(3em)

 
    #block(
      width: 60%,
      stroke: (left: 2pt + rgb("#b80000")),
      inset: (left: 12pt, y: 8pt),
      [
        #set text(size: 11pt)
        #grid(
          columns: (auto, 1fr),
          row-gutter: 8pt,
          column-gutter: 10pt,
          align: (right, left),
          [*Alumno:*], [Juan Marco Castro Villalobos],
          [*Email:*], [22497611@],
          [*Profesor:*], [Robledano Abasolo, Alfredo],
          [*Fecha:*], [17/5/2026],
        )
      ],
    )
  ]
  #v(2fr)
  #align(center)[
    #text(size: 10pt, fill: rgb("#aaaaaa"))[Universidad Europea de Madrid · Grado en Ingeniería de Ciberseguridad]
  ]
  #v(0.5fr)
]


#page(numbering: none, header: none, footer: none)[
  #text(size: 18pt, weight: "bold", fill: rgb("#1a1a2e"))[Índice de contenidos]
  #v(0.5em)
  #line(length: 100%, stroke: 1pt + rgb("#b80000"))
  #v(1em)
  #outline(title: none, indent: 1.5em, depth: 3)
]

#counter(page).update(1)



= Detección de envenenamiento ARP

== Análisis conceptual del ataque ARP Spoofing



ARP spoofing es un ataque en el cual se suplantan las direcciones MAC Address de capa 2 (enlace de datos) con las direcciones asociadas IPs; Basicamente el enfoque de deste ataque es que bajo el envio constante de replys se cambie la mac asociada a la ip que queremos, por lo que si queremos atacar una direccion en especifico debemos de enviar constantemente ARP replys con la direccion mac de nosotros como atacates suplantandola por otra ipv4. Esto sucede porque ARP no cuenta con alguna verificacion para saber si la mac asociada a esa ip que se nos indica es la legitima.


== Diseño del escenario de red

=== Topología y justificación técnica
\
La topología se diseña con dos redes separadas para replicar fielmente el comportamiento de una red corporativa real. La lan_interna (172.20.0.0/24) representa el segmento de red local donde conviven los equipos de usuario y el gateway, que es exactamente el escenario donde un ataque de ARP Spoofing es viable. ARP opera exclusivamente en Capa 2 dentro de un mismo dominio de broadcast, lo que significa que los frames ARP Reply nunca cruzan un router. Por esta razón, el atacante debe estar conectado al mismo segmento de red que la víctima y el gateway para poder inyectar respuestas ARP falsas.

La lan_externa (172.30.0.0/24) alberga el servidor web y simula un recurso externo al que la víctima necesita acceder. Esta separación obliga a que todo el tráfico de la víctima hacia el exterior pase obligatoriamente por el router, replicando el flujo real de cualquier red con NAT. Sin esta separación, no existiría un flujo de tráfico legítimo que interceptar y el ataque MITM carecería de sentido práctico.

El router actúa como único punto de interconexión entre ambas redes mediante dos interfaces de red, una en cada segmento. Tiene habilitado ip_forward y una regla de MASQUERADE en iptables que realiza NAT sobre el tráfico saliente, exactamente como lo haría un router doméstico o corporativo. La víctima tiene configurada su ruta por defecto apuntando a la IP del router (172.20.0.1), simulando la asignación que recibiría por DHCP en un entorno real.

El nodo atacante comparte la lan_interna con capacidades NET_ADMIN y NET_RAW habilitadas, que son necesarias para que herramientas como bettercap puedan construir e inyectar frames ARP directamente en la interfaz de red a nivel de Capa 2, algo que Docker restringe por defecto como medida de seguridad.
#figure(
  image("images/topologia.jpeg", width: 80%),
  caption: [Tabla ARP antes del envenenamiento],
)

=== Configuración Docker Compose


```yaml
version: "3.8"



services:

  # ─── VÍCTIMA ────────────────────────────────────────────────
  # Nodo que será objetivo del envenenamiento ARP.
  # Tiene Scapy instalado para ejecutar la función alert_arpspoof.
  victim:
    image: python:3.11-slim
    container_name: victim
    hostname: victim
    command: >
      bash -c "
        apt-get update && apt-get install -y iproute2 iputils-ping net-tools curl tcpdump &&
        pip install scapy &&
        ip route del default 2>/dev/null;
        ip route add default via 172.20.0.1 &&
        echo 'Victim ready' &&
        tail -f /dev/null
      "
    networks:
      lan_interna:
        ipv4_address: 172.20.0.10
    cap_add:
      - NET_ADMIN
      - NET_RAW
    tty: true
    stdin_open: true

  # ─── ROUTER / GATEWAY ──────────────────────────────────────
  # Doble interfaz: conecta lan_interna con lan_externa.
  # Activa ip_forward para reenviar tráfico entre ambas redes.
  router:
    image: alpine:3.19
    container_name: router
    hostname: router
    command: >
      sh -c "
        apk add --no-cache iproute2 iptables tcpdump &&
        sysctl -w net.ipv4.ip_forward=1 &&
        iptables -t nat -A POSTROUTING -o eth1 -j MASQUERADE &&
        echo 'Router ready - IP forwarding ON' &&
        tail -f /dev/null
      "
    networks:
      lan_interna:
        ipv4_address: 172.20.0.1
      lan_externa:
        ipv4_address: 172.30.0.1
    cap_add:
      - NET_ADMIN
      - NET_RAW
    sysctls:
      - net.ipv4.ip_forward=1
    tty: true

  # ─── SERVIDOR WEB (red externa) ────────────────────────────
  # Simula un recurso externo al que la víctima quiere acceder.
  webserver:
    image: nginx:alpine
    container_name: webserver
    hostname: webserver
    networks:
      lan_externa:
        ipv4_address: 172.30.0.10
    tty: true

  # ─── ATACANTE / BETTERCAP ──────────────────────────────────
  # Nodo desde el que se lanza el ARP Spoofing con bettercap.
  # Comparte la lan_interna con la víctima y el router.
  attacker:
    image: python:3.11-slim
    container_name: attacker
    hostname: attacker
    command: >
      bash -c "
        apt-get update &&
        apt-get install -y iproute2 iputils-ping net-tools curl tcpdump dsniff libpcap-dev &&
        pip install scapy &&
        echo 'Attacker ready' &&
        tail -f /dev/null
      "
    networks:
      lan_interna:
        ipv4_address: 172.20.0.50
    cap_add:
      - NET_ADMIN
      - NET_RAW
    tty: true
    stdin_open: true

# ─── DEFINICIÓN DE REDES ──────────────────────────────────────
networks:
  lan_interna:
    driver: bridge
    ipam:
      config:
        - subnet: 172.20.0.0/24
          gateway: 172.20.0.254
  lan_externa:
    driver: bridge
    ipam:
      config:
        - subnet: 172.30.0.0/24
          gateway: 172.30.0.254
```

== Ejecución del ataque con Bettercap

=== Configuración y lanzamiento
#figure(
  image("images/dockercomposeup.jpeg", width: 80%),
  caption: [Docker compose up entorno],
)

#figure(
  image("images/equiposconexion.jpeg", width: 80%),
  caption: [verificacion de conexion de dispositivos en la red],
)
=== 
En este caso debemos de prestar atencion, como evidencia se adjunta que la tabla ARP esta limpia y que la mac del router es la direccion: 02:42:ac:14:00:01
\

\
===
Ahora debmos de correr de primero un PING para generar trafivo desde la victima hasta el router
#figure(
  image("images/traficovictima.jpeg", width: 80%),
  caption: [Generamos Trafico desde victima con un ping constante],
)
\
\
#pagebreak()
=== 
Ahora procedemos a entrar a la interfaz del atacante con bettercap medite el comando: 
```bash
docker exec -it attacker /app/bettercap -iface eth0
```
#figure(
  image("images/better1.jpeg", width: 80%),
  caption: [inicio de interfaz de bettercap],
)

===
Procedemos a Descrubir los hosts con: 
```bash
net.probe on
```
#figure(
  image("images/netprobe1.jpeg", width: 80%),
  caption: [Evidencia de netprobe on],
)

#pagebreak()
=== 
evidencia de host encontrados con: 
```bash
net.show 
```
#figure(
  image("images/netshow.jpeg", width: 80%),
  caption: [Evidencia de host encontrados],
)



== Evidencias del envenenamiento

Ahora bien ya con los host encontrados podemos lanzar el ataque con el uso de 3 lineas de comando especificando los targets que queremos envenenar y activando el spoof.
```bash
set arp.spoof.targets 172.20.0.10,172.20.0.1
set arp.spoof.internal true
arp.spoof on

```
#figure(
  image("images/arp1.jpeg", width: 80%),
  caption: [Evidencia de envio de ataque con bettercap],
)
#pagebreak()
=== Verificacion de ataque 
Haciendo uso del comando siguiente podemos comroobar que la mac asociada a la direccion 172.20.0.1 es la del atacante mac:02:42:ac:14:00:32
```bash
docker exec -it victim bash -c "arp -n"
```
#figure(
  image("images/ataque1.jpeg", width: 80%),
  caption: [Evidencia de envio de ataque con bettercap],
)

== Función de detección `alert_arpspoof`

=== Diseño de la firma de detección


Ahora para pode detectar  el ataque usamos el aler_arpspoof.py con los comandos:
```bash
docker cp alert_arpspoof.py victim:/alert_arpspoof.py
docker exec -it victim python3 /alert_arpspoof.py
```
#figure(
  image("images/resultadoscanner.jpeg", width: 80%),
  caption: [Evidencia de resultado de implementacion de scanner],
)

La función alert_arpspoof opera como un sistema de detección de intrusos (IDS) basado en firmas a nivel de protocolo ARP. El detector utiliza Scapy para capturar en tiempo real todos los paquetes ARP que circulan por la interfaz eth0 del nodo víctima, aplicando un filtro BPF (Berkeley Packet Filter) con la expresión "arp" para descartar cualquier tráfico que no sea relevante.

De los dos tipos de mensajes ARP que existen, la función analiza exclusivamente los ARP Reply (código de operación op=2, también conocido como "is-at"), ignorando los ARP Request (op=1). Esta decisión se fundamenta en que los ARP Reply son los mensajes que actualizan la caché ARP de los hosts receptores: cuando un equipo recibe un ARP Reply, almacena la asociación IP-MAC que contiene sin verificar si previamente había enviado un Request solicitando esa información. Los ARP Request, por el contrario, son consultas que no modifican las tablas ARP de otros hosts y por tanto no representan un vector de ataque directo.

De cada ARP Reply capturado se extraen dos campos del encabezado ARP: el campo psrc (Protocol Source Address), que contiene la dirección IP que el remitente dice poseer, y el campo hwsrc (Hardware Source Address), que contiene la dirección MAC del remitente. Estos dos campos son exactamente los que un atacante falsifica durante un envenenamiento ARP: el atacante envía paquetes donde psrc contiene la IP del router pero hwsrc contiene su propia MAC.

El detector implementa dos firmas de detección complementarias. La primera firma mantiene un diccionario interno que registra la primera asociación IP-MAC observada para cada dirección IP. Cuando llega un ARP Reply cuya IP ya está registrada pero con una MAC diferente a la almacenada, el sistema genera una alerta de tipo "ARP Spoofing detectado", indicando la IP afectada, la MAC legítima original y la MAC falsa del atacante. En una red estable, la MAC asociada a una IP no cambia espontáneamente, por lo que cualquier cambio es una anomalía que requiere investigación.

La segunda firma mantiene un diccionario inverso que mapea cada MAC al conjunto de IPs que ha reclamado. Cuando una misma MAC aparece asociada a más de una IP, el sistema genera una alerta de tipo "MAC duplicada en múltiples IPs". Esta firma es especialmente eficaz para detectar ataques de envenenamiento bidireccional (full-duplex), donde la MAC del atacante aparece asociada simultáneamente a la IP de la víctima y a la IP del router, situación que en condiciones legítimas no ocurre en una red convencional.


=== Implementación en Scapy


```python
def alert_arpspoof(packet):
    """
    Callback que Scapy ejecuta por cada paquete ARP capturado.
    Solo analiza ARP Replies (op=2) porque son los que actualizan
    la caché ARP de la víctima. Los ARP Requests (op=1) no modifican
    tablas y por tanto no representan una amenaza directa.
    """

    # Filtrar: solo ARP Replies (is-at)
    if not packet.haslayer(ARP) or packet[ARP].op != 2:
        return

    ip_src = packet[ARP].psrc      # IP que dice tener el remitente
    mac_src = packet[ARP].hwsrc    # MAC real del remitente

    timestamp = datetime.now().strftime("%H:%M:%S")

    # ─── Detección 1: Cambio de MAC para una IP conocida ─────
    if ip_src in arp_table:
        mac_anterior = arp_table[ip_src]
        if mac_anterior != mac_src:
            print(f"\n{'='*65}")
            print(f"[{timestamp}] ⚠️  ALERTA: ARP SPOOFING DETECTADO")
            print(f"{'='*65}")
            print(f"  IP afectada   : {ip_src}")
            print(f"  MAC legítima  : {mac_anterior}")
            print(f"  MAC falsa     : {mac_src}")
            print(f"  Descripción   : La IP {ip_src} ha cambiado de MAC.")
            print(f"                  Un atacante ({mac_src}) está suplantando")
            print(f"                  al host legítimo ({mac_anterior}).")
            print(f"{'='*65}\n")
    else:
        # Primera vez que vemos esta IP: registrar como legítima
        arp_table[ip_src] = mac_src
        print(f"[{timestamp}] [INFO] Registrada asociación legítima: "
              f"{ip_src} → {mac_src}")

    # ─── Detección 2: Una MAC reclama múltiples IPs ───────────
    if mac_src not in mac_to_ips:
        mac_to_ips[mac_src] = set()
    mac_to_ips[mac_src].add(ip_src)

    if len(mac_to_ips[mac_src]) > 1:
        ips_reclamadas = ", ".join(mac_to_ips[mac_src])
        print(f"\n{'='*65}")
        print(f"[{timestamp}] ⚠️  ALERTA: MAC DUPLICADA EN MÚLTIPLES IPs")
        print(f"{'='*65}")
        print(f"  MAC sospechosa : {mac_src}")
        print(f"  IPs reclamadas : {ips_reclamadas}")
        print(f"  Descripción    : Una única MAC está respondiendo por")
        print(f"                   múltiples IPs. Indicador de MITM.")
        print(f"{'='*65}\n")


def main():
    print("=" * 65)
    print("  ARP Spoofing Detector — Scapy")
    print("  Monitorizando tráfico ARP en eth0...")
    print("  Presiona Ctrl+C para detener.")
    print("=" * 65)
    print()

    # Sniff filtra solo paquetes ARP en la interfaz eth0.
    # store=0 evita acumular paquetes en memoria.
    sniff(
        iface="eth0",
        filter="arp",
        prn=alert_arpspoof,
        store=0
    )


if __name__ == "__main__":
    main()

```


== Análisis desde la Kill Chain

El ARP Spoofing se sitúa entre las fases de movimiento lateral y acción sobre el objetivo de la Kill Chain. El atacante ya tiene acceso a la red local y utiliza el envenenamiento para interceptar comunicaciones entre la víctima y el gateway, capturando credenciales o modificando tráfico en tránsito.

El atacante deja como artefactos un volumen anómalo de ARP Reply no solicitados y la aparición de una misma MAC asociada a múltiples IPs en las tablas del switch. Un Blue Team detectaría esta actividad mediante arpwatch, Dynamic ARP Inspection (DAI) en switches gestionados, o un detector basado en firmas como el desarrollado en esta práctica.

#pagebreak()

// PARTE 2 — 


= Suplantación y anomalías DNS

== Marco teórico

=== Ataque de Kaminsky

El ataque de Kaminsky, publicado en 2008 por el investigador Dan Kaminsky, explota una debilidad fundamental en el protocolo DNS. Cuando un resolver recibe una consulta para un dominio que no tiene en caché, reenvía la consulta al servidor autoritativo y queda esperando la respuesta legítima. Durante esa ventana de espera, el atacante envía una ráfaga masiva de respuestas DNS falsificadas intentando que el resolver acepte una de ellas antes de que llegue la respuesta real.

Para que el resolver acepte una respuesta como válida, esta debe coincidir en el Transaction ID (un campo de 16 bits del encabezado DNS, lo que supone solo 65.536 combinaciones posibles). El atacante genera miles de respuestas con Transaction IDs aleatorios esperando acertar alguno mediante fuerza bruta, en lo que se conoce como un birthday attack aplicado al espacio de identificadores DNS.

La innovación del ataque de Kaminsky frente a técnicas anteriores es que el atacante consulta subdominios inexistentes (como aaaa.dominio.com, aaab.dominio.com) en lugar de esperar a que expire la caché de un registro existente. Cada subdominio inexistente genera una nueva consulta al autoritativo con un nuevo Transaction ID, multiplicando las oportunidades de inyectar una respuesta falsa. Si el atacante acierta el Transaction ID, puede envenenar la caché del resolver no solo para ese subdominio sino para toda la zona del dominio mediante registros adicionales en la sección de autoridad de la respuesta falsa.

=== DNS Snooping y subdominios falsos

El DNS Snooping es una técnica de reconocimiento que permite a un atacante determinar qué dominios han sido consultados previamente por los usuarios de un resolver, revelando información sobre la infraestructura interna y los servicios utilizados por una organización. El atacante envía consultas al resolver con el flag de recursión desactivado (RD=0): si el resolver devuelve una respuesta, significa que el dominio estaba en caché porque alguien lo consultó previamente; si no la devuelve, ese dominio no ha sido visitado.

La generación masiva de consultas a subdominios falsos se relaciona directamente con el ataque de Kaminsky. El atacante genera ráfagas de consultas hacia subdominios inexistentes de un dominio objetivo (como xyz123.lab.local, abc456.lab.local) con el fin de forzar al resolver a realizar consultas al servidor autoritativo. Cada una de estas consultas representa una oportunidad para inyectar una respuesta falsa y envenenar la caché. La detección de estas ráfagas mediante un umbral de volumen permite identificar tanto intentos de envenenamiento como actividades de reconocimiento sobre la infraestructura DNS.

== Diseño del escenario de red

=== Topología DNS

El escenario se compone de tres nodos dentro de una única red (172.40.0.0/24). El cliente (172.40.0.10) actúa como el origen de las consultas DNS y como punto de ejecución del detector. El DNS resolver (172.40.0.20) es un servidor BIND9 configurado en modo recursivo que recibe las consultas del cliente, las resuelve consultando al servidor autoritativo y almacena las respuestas en caché. El servidor DNS autoritativo (172.40.0.30) es un BIND9 configurado como autoridad para la zona lab.local, respondiendo únicamente por los registros definidos en su fichero de zona.

La separación entre resolver y servidor autoritativo replica la arquitectura DNS real donde los resolvers de una organización (como los de un ISP o un servidor interno) no poseen la información de zona sino que la obtienen consultando a los servidores autoritativos. Esta separación es fundamental para el ataque de Kaminsky, ya que la ventana de vulnerabilidad existe precisamente en el tramo entre el resolver y el autoritativo, donde el atacante intenta inyectar respuestas falsas antes de que llegue la legítima.

#figure(
  image("images/topologia2.jpeg", width: 80%),
  caption: [Imagen de topoliga para el DNS],
)

=== Configuración Docker Compose

El fichero docker-compose.yml define los tres contenedores del escenario. Los servidores DNS utilizan la imagen oficial ubuntu/bind9 con volúmenes que montan los ficheros de configuración de BIND9. El cliente utiliza python:3.11-slim con Scapy y dnsutils instalados para ejecutar tanto el detector como el script de ataque.



```yaml
services:

  dns_server:
    image: ubuntu/bind9:latest
    container_name: dns_server
    hostname: dns_server
    volumes:
      - ./config/authoritative/named.conf:/etc/bind/named.conf
      - ./config/authoritative/db.lab.local:/etc/bind/db.lab.local
    networks:
      dns_net:
        ipv4_address: 172.40.0.30
    cap_add:
      - NET_ADMIN
      - NET_RAW
    tty: true

  dns_resolver:
    image: ubuntu/bind9:latest
    container_name: dns_resolver
    hostname: dns_resolver
    volumes:
      - ./config/resolver/named.conf:/etc/bind/named.conf
    networks:
      dns_net:
        ipv4_address: 172.40.0.20
    cap_add:
      - NET_ADMIN
      - NET_RAW
    tty: true

  client:
    image: python:3.11-slim
    container_name: client
    hostname: client
    command: >
      bash -c "
        apt-get update && apt-get install -y
          iproute2 iputils-ping dnsutils tcpdump &&
        pip install scapy &&
        echo 'Client ready' &&
        tail -f /dev/null
      "
    networks:
      dns_net:
        ipv4_address: 172.40.0.10
    cap_add:
      - NET_ADMIN
      - NET_RAW
    tty: true
    stdin_open: true

networks:
  dns_net:
    driver: bridge
    ipam:
      config:
        - subnet: 172.40.0.0/24
          gateway: 172.40.0.254
```

#figure(
  image("images/ejecucioncontenedores.jpeg", width: 80%),
  caption: [Contenedores del escenario DNS en ejecución],
)

Se verifica que la resolución DNS funciona correctamente consultando un registro existente del dominio lab.local desde el cliente hacia el resolver:

#figure(
  image("images/resoluciondns.jpeg", width: 80%),
  caption: [Resolución exitosa de www.lab.local a través del resolver],
)

== Función de detección `alert_dnssnooping`

=== Diseño de la firma por umbral (Threshold)

La firma de detección se basa en el análisis de volumen de consultas DNS a subdominios inexistentes dentro de una ventana temporal configurable. En condiciones normales, un cliente legítimo genera consultas DNS esporádicas a dominios conocidos y existentes. Una ráfaga de consultas a subdominios aleatorios del mismo dominio en un periodo corto de tiempo es un patrón anómalo que indica un posible intento de envenenamiento de caché tipo Kaminsky o una actividad de reconocimiento DNS.

El detector monitoriza las respuestas NXDOMAIN (código de respuesta que indica que el subdominio consultado no existe) y mantiene un contador por dominio base dentro de una ventana temporal de 30 segundos. Cuando el número de respuestas NXDOMAIN para un mismo dominio base supera un umbral de 10 consultas dentro de esa ventana, se genera una alerta. El umbral de 10 se establece como punto de equilibrio entre sensibilidad y falsos positivos: un usuario legítimo raramente genera más de 2-3 consultas fallidas consecutivas al mismo dominio, mientras que un ataque de Kaminsky requiere cientos o miles de consultas para tener probabilidades de éxito.

=== Implementación en Python

La función `alert_dnssnooping` utiliza Scapy para capturar paquetes DNS en la interfaz de red, filtrando únicamente respuestas con código NXDOMAIN (rcode=3). Cada respuesta NXDOMAIN se registra en un diccionario agrupado por dominio base, y se evalúa si el volumen dentro de la ventana temporal supera el umbral configurado.

```python
#!/usr/bin/env python3
from scapy.all import sniff, DNS, DNSQR, IP
from datetime import datetime
import time

THRESHOLD = 10
WINDOW = 30
nxdomain_tracker = {}

def get_base_domain(qname):
    parts = qname.rstrip(".").split(".")
    if len(parts) >= 2:
        return ".".join(parts[-2:])
    return qname.rstrip(".")

def alert_dnssnooping(packet):
    if not packet.haslayer(DNS):
        return
    dns_layer = packet[DNS]
    if dns_layer.qr != 1 or dns_layer.rcode != 3:
        return
    if not dns_layer.haslayer(DNSQR):
        return
    qname = dns_layer[DNSQR].qname.decode(
        "utf-8", errors="ignore")
    base_domain = get_base_domain(qname)
    timestamp = datetime.now().strftime("%H:%M:%S")
    now = time.time()
    if base_domain not in nxdomain_tracker:
        nxdomain_tracker[base_domain] = []
    nxdomain_tracker[base_domain].append(now)
    nxdomain_tracker[base_domain] = [
        t for t in nxdomain_tracker[base_domain]
        if now - t <= WINDOW
    ]
    count = len(nxdomain_tracker[base_domain])
    print(f"[{timestamp}] NXDOMAIN: {qname} "
          f"(base: {base_domain}) "
          f"[{count}/{THRESHOLD} en {WINDOW}s]")
    if count >= THRESHOLD:
        src_ip = (packet[IP].src
                  if packet.haslayer(IP)
                  else "desconocida")
        print(f"\n{'='*65}")
        print(f"[{timestamp}] ALERTA: DNS SNOOPING "
              f"/ KAMINSKY DETECTADO")
        print(f"{'='*65}")
        print(f"  Dominio base       : {base_domain}")
        print(f"  Consultas NXDOMAIN : {count} en "
              f"{WINDOW}s")
        print(f"  Umbral             : {THRESHOLD}")
        print(f"  Origen             : {src_ip}")
        print(f"{'='*65}\n")
        nxdomain_tracker[base_domain] = []

sniff(iface="eth0", filter="udp port 53",
      prn=alert_dnssnooping, store=0)
```

== Script de validación en Scapy

=== Generación de tráfico de ataque

El script de validación simula un ataque de tipo Kaminsky generando 30 consultas DNS a subdominios aleatorios inexistentes del dominio lab.local. Cada consulta se construye con Scapy como un paquete IP/UDP/DNS dirigido al resolver en 172.40.0.20, con el flag de recursión activado (rd=1) para forzar al resolver a consultar al autoritativo.

```python
#!/usr/bin/env python3
from scapy.all import IP, UDP, DNS, DNSQR, send
import random, string, time

DNS_RESOLVER = "172.40.0.20"
DOMAIN = "lab.local"
NUM_QUERIES = 30
DELAY = 0.1

def random_subdomain(length=8):
    return "".join(random.choices(
        string.ascii_lowercase + string.digits,
        k=length))

for i in range(NUM_QUERIES):
    sub = random_subdomain()
    fqdn = f"{sub}.{DOMAIN}"
    pkt = (IP(dst=DNS_RESOLVER)
           / UDP(dport=53)
           / DNS(rd=1,
                 qd=DNSQR(qname=fqdn, qtype="A")))
    send(pkt, verbose=0)
    print(f"[{i+1}/{NUM_QUERIES}] Enviada: {fqdn}")
    time.sleep(DELAY)

print(f"\nRafaga completada: {NUM_QUERIES} consultas "
      f"a subdominios inexistentes de {DOMAIN}")
```

=== Resultados y evidencias

Al ejecutar el script de ataque, el generador envió 30 consultas a subdominios aleatorios inexistentes como c2zpkfvg.lab.local, l2cdeyiw.lab.local, entre otros. El detector capturó las respuestas NXDOMAIN correspondientes y al alcanzar el umbral de 10 consultas dentro de la ventana de 30 segundos, generó la alerta de detección. En total se dispararon 3 alertas consecutivas, una cada 10 respuestas NXDOMAIN, confirmando el correcto funcionamiento del sistema de detección por umbral.

#figure(
  image("images/ejecuciondescript.jpeg", width: 80%),
  caption: [Script de ataque generando consultas a subdominios inexistentes],
)

#figure(
  image("images/salida.jpeg", width: 80%),
  caption: [Alertas del detector al superar el umbral de NXDOMAIN],
)

== Análisis desde la Kill Chain

El DNS Snooping se sitúa en la fase de reconocimiento de la Kill Chain, donde el atacante recopila información sobre la infraestructura del objetivo. El envenenamiento de caché DNS mediante el ataque de Kaminsky corresponde a la fase de weaponization y delivery, ya que permite redirigir el tráfico de la víctima hacia servidores controlados por el atacante sin necesidad de comprometer directamente el equipo de la víctima.

Las trazas que deja el atacante incluyen un volumen anómalo de consultas a subdominios inexistentes en los logs del resolver, múltiples respuestas NXDOMAIN concentradas en ventanas temporales cortas, y patrones de subdominios con nombres aleatorios que no corresponden a la nomenclatura legítima de la organización. 
#pagebreak()

= Conclusiones

Esta práctica ha permitido implementar y validar dos sistemas de detección basados en firmas para ataques de red en distintas capas del modelo OSI. La detección de ARP Spoofing opera en Capa 2 monitorizando cambios en las asociaciones IP-MAC, mientras que la detección de anomalías DNS opera en Capa 7 analizando patrones de volumen en las consultas de resolución de nombres. Ambos detectores comparten el mismo principio fundamental: establecer un comportamiento base legítimo y alertar cuando se observan desviaciones que coinciden con patrones de ataque conocidos.

La principal diferencia entre ambos enfoques radica en la naturaleza de la firma. En ARP la detección es determinista (un cambio de MAC es una anomalía binaria), mientras que en DNS la detección es probabilística basada en umbrales, lo que introduce el reto de calibrar la sensibilidad para minimizar falsos positivos sin sacrificar la capacidad de detección. En un entorno real, estos detectores se complementarían con herramientas de correlación de eventos (SIEM) que permitirían cruzar alertas de ambas capas para identificar ataques complejos que combinan envenenamiento ARP con suplantación DNS.


= Referencias

- Kaminsky, D. (2008). "It's the End of the Cache as We Know It". Black Hat USA 2008.
- Scapy Project. Documentación oficial. https://scapy.readthedocs.io/
- Bettercap Project. Documentación oficial. https://www.bettercap.org/
- BIND 9 Administrator Reference Manual. Internet Systems Consortium. https://bind9.readthedocs.io/
- Plummer, D. (1982). RFC 826: An Ethernet Address Resolution Protocol. IETF.
- Mockapetris, P. (1987). RFC 1035: Domain Names - Implementation and Specification. IETF.
- Hutchins, E. et al. (2011). "Intelligence-Driven Computer Network Defense Informed by Analysis of Adversary Campaigns and Intrusion Kill Chains". Lockheed Martin.