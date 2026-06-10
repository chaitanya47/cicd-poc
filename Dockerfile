FROM python:3.11-slim
WORKDIR /app
COPY app.py .
RUN pip install flask
RUN apt-get update && apt-get install -y curl && rm -rf /var/lib/apt/lists/*
EXPOSE 5000
HEALTHCHECK --interval=15s --timeout=3s CMD curl -f http://localhost:5000/health || exit 1
CMD ["python", "app.py"]
