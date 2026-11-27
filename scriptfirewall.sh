#!/bin/bash
# Flushing all rules
iptables -F
iptables -X
# Setting default filter policy
iptables -P INPUT DROP
iptables -P OUTPUT DROP
iptables -P FORWARD DROP
# Allow unlimited traffic on loopback
iptables -A INPUT -i lo -j ACCEPT
iptables -A OUTPUT -o lo -j ACCEPT
# Allow incoming ssh
iptables -A INPUT -p tcp --dport 22 -m conntrack --ctstate NEW,ESTABLISHED -j
ACCEPT
iptables -A OUTPUT -p tcp --sport 22 -m conntrack --ctstate ESTABLISHED -j
ACCEPT
# allow incoming dns
iptables -A INPUT -p udp --dport 53 -j  ACCEPT
iptables -A OUTPUT -p udp --sport 53 -j ACCEPT
iptables -A INPUT -p tcp --dport 53 -j  ACCEPT
iptables -A OUTPUT -p tcp --sport 53 -j ACCEPT
# Allow all for lan to wan
iptables -A OUTPUT -m conntrack --ctstate NEW,ESTABLISHED -j ACCEPT
iptables -A INPUT -m conntrack --ctstate ESTABLISHED -j ACCEPT
# web
iptables -A INPUT -p tcp --dport 443 -m conntrack --ctstate NEW,ESTABLISHED -j
ACCEPT
# DNAT web server 443
iptables -t nat -A PREROUTING -i wlx002df45b09dc -p tcp --dport 443 -j DNAT --to-
destination 192.168.1.2:443
iptables -A FORWARD -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT
iptables -A FORWARD -p tcp -d 192.168.1.2 --dport 443 -m conntrack --ctstate NEW
-j ACCEPT

# NAT
iptables -t nat -A POSTROUTING -i eno1 -o wlx002df45b09dc -j MASQUERADE
iptables -A FORWARD -i eno1 -o wlx002df45b09dc -m conntrack --ctstate
NEW,ESTABLISHED -j ACCEPT
iptables -A FORWARD -i wlx002df45b09dc -o eno1 -m conntrack --ctstate
RELATED,ESTABLISHED -j ACCEPT
