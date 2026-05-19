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
    qname = dns_layer[DNSQR].qname.decode("utf-8", errors="ignore")
    base_domain = get_base_domain(qname)
    timestamp = datetime.now().strftime("%H:%M:%S")
    now = time.time()
    if base_domain not in nxdomain_tracker:
        nxdomain_tracker[base_domain] = []
    nxdomain_tracker[base_domain].append(now)
    nxdomain_tracker[base_domain] = [
        t for t in nxdomain_tracker[base_domain] if now - t <= WINDOW
    ]
    count = len(nxdomain_tracker[base_domain])
    print(f"[{timestamp}] NXDOMAIN: {qname} (base: {base_domain}) [{count}/{THRESHOLD} en {WINDOW}s]")
    if count >= THRESHOLD:
        src_ip = packet[IP].src if packet.haslayer(IP) else "desconocida"
        print(f"\n{'='*65}")
        print(f"[{timestamp}] ALERTA: DNS SNOOPING / KAMINSKY DETECTADO")
        print(f"{'='*65}")
        print(f"  Dominio base       : {base_domain}")
        print(f"  Consultas NXDOMAIN : {count} en {WINDOW}s")
        print(f"  Umbral             : {THRESHOLD}")
        print(f"  Origen             : {src_ip}")
        print(f"  Descripcion        : Rafaga de consultas a subdominios")
        print(f"                       inexistentes detectada. Posible")
        print(f"                       envenenamiento de cache DNS.")
        print(f"{'='*65}\n")
        nxdomain_tracker[base_domain] = []

print("=" * 65)
print("  DNS Snooping Detector")
print(f"  Umbral: {THRESHOLD} NXDOMAIN en {WINDOW}s")
print("  Monitorizando trafico DNS en eth0...")
print("  Presiona Ctrl+C para detener.")
print("=" * 65)
sniff(iface="eth0", filter="udp port 53", prn=alert_dnssnooping, store=0)