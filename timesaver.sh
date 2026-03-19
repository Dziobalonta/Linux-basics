#!/bin/bash
 
###
# Pobierz aktualny czas z serwera NTP
# Źródło: https://tldp.org/LDP/abs/html/devref1.html
# UWAGA: może NIE działać na serwerze SPK (ze względu na zablokowane porty)
### 
 
cat </dev/tcp/time.nist.gov/13