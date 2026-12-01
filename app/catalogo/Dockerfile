FROM public.ecr.aws/docker/library/python:3.12-slim
WORKDIR /app
COPY app.py .
ARG VERSION=desconocida
ENV VERSION=$VERSION
# El proceso no corre como administrador dentro del contenedor
USER nobody
EXPOSE 8080
CMD ["python", "app.py"]
