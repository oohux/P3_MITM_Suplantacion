#!/usr/bin/env python3
"""
alert_arpspoof.py — Detector de ARP Spoofing basado en Scapy
Práctica 3: MITM y Suplantación

Este script monitoriza el tráfico ARP en tiempo real y detecta
anomalías que indican un ataque de envenenamiento ARP:
  1. Cambio de MAC asociada a una IP conocida.
  2. Una misma MAC reclamando múltiples IPs (suplantación bidireccional).
"""

from scapy.all import sniff, ARP
from datetime import datetime

# ─── Tabla de asociaciones legítimas IP → MAC ────────────────
# Se construye dinámicamente con el primer ARP Reply observado
# para cada IP. Cualquier cambio posterior se considera anomalía.
arp_table = {}

# ─── Registro inverso MAC → set(IPs) ─────────────────────────
# Permite detectar cuando una MAC reclama ser múltiples IPs,
# comportamiento típico de un ataque fullduplex.
mac_to_ips = {}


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
