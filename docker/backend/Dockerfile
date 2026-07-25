###############################################################################
# Backend Dockerfile - Flask API with Gunicorn (Production WSGI Server)
###############################################################################

# Use official Python 3.11 slim image (lightweight)
FROM python:3.11-slim-bookworm

# Set environment variables
ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PIP_NO_CACHE_DIR=1 \
    PIP_DISABLE_PIP_VERSION_CHECK=1

# Set working directory
WORKDIR /app

# Install system dependencies
# - gcc, g++: For compiling Python packages
# - postgresql-client: For PostgreSQL connection
# - curl: For health checks
RUN apt-get update && apt-get install -y --no-install-recommends \
    gcc \
    g++ \
    postgresql-client \
    curl \
    && rm -rf /var/lib/apt/lists/*

# Copy requirements file first (for better Docker layer caching)
COPY requirements.txt .

# Install Python dependencies
RUN pip install --upgrade pip && \
    pip install -r requirements.txt

# Copy application code
COPY . .

# Create directories for sessions and logs
RUN mkdir -p /app/sessions /app/logs

# Expose port 8000 for the Flask API
EXPOSE 8000

# Health check - ensures the container is running properly
HEALTHCHECK --interval=30s --timeout=10s --start-period=40s --retries=3 \
    CMD curl -f http://localhost:8000/api/health || exit 1

# Run Gunicorn (production WSGI server)
# --bind: Listen on all interfaces, port 8000
# --workers: Number of worker processes (2 * CPU cores + 1 is recommended)
# --threads: Threads per worker
# --timeout: Worker timeout in seconds
# --access-logfile: Log all requests
# --error-logfile: Log errors
CMD ["gunicorn", \
     "--bind", "0.0.0.0:8000", \
     "--workers", "4", \
     "--threads", "2", \
     "--timeout", "120", \
     "--access-logfile", "-", \
     "--error-logfile", "-", \
     "--log-level", "info", \
     "src.api.app:app"]
