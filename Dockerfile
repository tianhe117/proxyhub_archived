FROM python:3.12-slim AS builder
WORKDIR /src
COPY pyproject.toml .
COPY app/ app/
RUN python -m pip wheel --no-cache-dir -w /wheels .

FROM python:3.12-slim
ENV PYTHONDONTWRITEBYTECODE=1 PYTHONUNBUFFERED=1 HOME=/data
RUN --mount=type=bind,from=builder,source=/wheels,target=/wheels \
    python -m pip install --no-cache-dir --no-index --find-links=/wheels proxyhub \
    && mkdir /data && chown 1000:1000 /data
USER 1000:1000
WORKDIR /data
EXPOSE 8080/tcp
ENTRYPOINT ["proxyhub", "--data-dir", "/data"]
