FROM python:3.12-slim

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1

# Install system dependencies
RUN apt-get update \
    && apt-get install -y --no-install-recommends \
       build-essential \
       libpq-dev \
       libjpeg-dev \
       zlib1g-dev \
       curl \
       netcat-openbsd \
    && rm -rf /var/lib/apt/lists/*

# Create non-root user
RUN useradd --create-home --uid 1000 appuser

WORKDIR /app

# Install Python dependencies
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt uvicorn[standard] psycopg2-binary

# Copy application
COPY . .


# Set permissions
RUN mkdir -p staticfiles media \
    && chown -R appuser:appuser /app

# Copy entrypoints
COPY docker/entrypoint.sh /entrypoint.sh
COPY docker/railway-entrypoint.sh /railway-entrypoint.sh
RUN chmod +x /entrypoint.sh /railway-entrypoint.sh

USER appuser

# Railway sets PORT dynamically; default to 8000 for local use
ENV PORT=8000
EXPOSE ${PORT}

ENTRYPOINT ["/entrypoint.sh"]
CMD ["uvicorn", "horilla.asgi:application", "--host", "0.0.0.0", "--port", "8000"]
