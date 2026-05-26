FROM python:3.11-slim

WORKDIR /app

# Install app dependencies first to maximize Docker layer cache reuse.
COPY requirements.txt ./
RUN pip install --no-cache-dir -r requirements.txt

COPY bookstore-api.py ./
COPY templates ./templates
COPY static ./static

EXPOSE 80

CMD ["python", "bookstore-api.py"]
