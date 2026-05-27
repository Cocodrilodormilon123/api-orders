FROM eclipse-temurin:17-jdk-jammy

# 1. Configuración del directorio de trabajo
ENV APP_HOME=/api-orders-app
RUN mkdir -p $APP_HOME
WORKDIR $APP_HOME

# 2. Instalación de dependencias para el HEALTHCHECK
RUN apt-get update && apt-get install -y curl && rm -rf /var/lib/apt/lists/*

# 3. Puerto a exponer (Ajustado a 8080)
EXPOSE 8080

# 4. Copiar el JAR generado (Usamos comodín para que encuentre el tuyo)
COPY target/*.jar app.jar

# 5. Configuración de seguridad (Usuario No-Root)
RUN useradd -m appuser && chown -R appuser:appuser $APP_HOME
USER appuser

# 6. Monitoreo de salud (Asegúrate de que tu Spring Boot tenga la dependencia actuator)
HEALTHCHECK --interval=30s --timeout=3s --start-period=40s \
    CMD curl -f http://localhost:8080/actuator/health || exit 1

# 7. Comando de arranque
ENTRYPOINT ["java", "-jar", "app.jar"]