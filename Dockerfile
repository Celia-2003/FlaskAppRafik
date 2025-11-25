# ----------- STAGE 1 : build ----------- 
FROM python:3.11-slim AS builder

WORKDIR /install

ENV PYTHONDONTWRITEBYTECODE=1
ENV PYTHONUNBUFFERED=1

# Installer dépendances système si besoin
RUN apt-get update && apt-get install -y --no-install-recommends \
    build-essential \
 && rm -rf /var/lib/apt/lists/*

# Installer requirements dans un dossier isolé
COPY requirements.txt .
RUN pip install --upgrade pip && \
    pip install --prefix=/install -r requirements.txt


# ----------- STAGE 2 : final image  ----------- 
FROM python:3.11-slim

WORKDIR /app

# Copier uniquement les libs déjà installées
COPY --from=builder /install /usr/local

# Copier ton code
COPY . .

# Créer un user non-root
RUN useradd -m appuser
USER appuser

EXPOSE 5000

CMD ["python", "app.py"]
