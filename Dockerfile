FROM python:3.13-slim
WORKDIR /app
RUN apt-get update && apt-get install -y --no-install-recommends fonts-dejavu-core && rm -rf /var/lib/apt/lists/*
COPY public-demo.zip.b64 /tmp/public-demo.zip.b64
RUN python -c "import base64, hashlib, io, zipfile, pathlib; raw=base64.b64decode(pathlib.Path('/tmp/public-demo.zip.b64').read_bytes(), validate=True); assert hashlib.sha256(raw).hexdigest()=='e2df3c94dca353c3c8be1767fd73e03f514ad64f4aeca87b215f0181dfa04a9e', 'Release checksum mismatch'; z=zipfile.ZipFile(io.BytesIO(raw)); z.extractall('/app')" && rm /tmp/public-demo.zip.b64
RUN pip install --no-cache-dir -r requirements.txt
RUN useradd -m -u 10001 inspector && mkdir -p /data && chown -R inspector:inspector /data /app
USER inspector
ENV INSPECTOR_DATA=/data
EXPOSE 8000
CMD ["sh","-c","exec python -m uvicorn app:app --host 0.0.0.0 --port ${PORT:-8000} --proxy-headers --forwarded-allow-ips=*"]
