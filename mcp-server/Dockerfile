FROM python:3.11-slim

WORKDIR /app

RUN pip install --no-cache-dir --upgrade pip==26.1.1

COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

COPY app ./app

ENV PYTHONUNBUFFERED=1
ENV PYTHONPATH=/app

CMD ["python", "-m", "app.main"]
