# Imagine mica pentru analiza logurilor de zbor FPV.
# Nu are nevoie de etti-an1: e un container "cu un singur scop".
FROM python:3.12-slim

ENV PYTHONUNBUFFERED=1 \
    PYTHONDONTWRITEBYTECODE=1 \
    PIP_NO_CACHE_DIR=1

WORKDIR /app

RUN pip install --no-cache-dir "pandas>=2.2" "numpy>=1.26" "anthropic>=0.60"

# Utilizator fara privilegii; /logs e volumul cu datele
RUN useradd --create-home --uid 1000 pilot \
    && mkdir -p /logs && chown pilot:pilot /logs
COPY --chown=pilot:pilot src/ /app/src/
COPY --chown=pilot:pilot samples/ /app/samples/
USER pilot

VOLUME ["/logs"]
EXPOSE 9001/udp

# Implicit: ajutorul CLI. compose.yaml alege comanda potrivita per serviciu.
CMD ["python", "src/analyze.py", "--help"]
