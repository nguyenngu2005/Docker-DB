# SQL Server 2019 (Linux)
FROM mcr.microsoft.com/mssql/server:2019-latest

ENV ACCEPT_EULA=Y \
    MSSQL_PID=Express \
    SA_PASSWORD="N1234567890@" \
    MEM_LIMIT_MB=768

# ====== Tuning & permission ======
# 10001 = mssql user; 0 = root group
USER 0
RUN mkdir -p /var/opt/mssql && \
    chown -R 10001:0 /var/opt/mssql

# Giới hạn bộ nhớ qua mssql.conf
RUN bash -lc 'printf "[memory]\nmemorylimitmb = %s\n" "${MEM_LIMIT_MB}" > /var/opt/mssql/mssql.conf' && \
    chown 10001:0 /var/opt/mssql/mssql.conf

# Tăng file handles (an toàn)
RUN echo "fs.file-max = 65536" >> /etc/sysctl.conf
# Chạy bằng user mssql (UID 10001)
USER 10001
EXPOSE 1433

HEALTHCHECK --interval=30s --timeout=5s --start-period=60s --retries=5 \
  CMD /opt/mssql-tools/bin/sqlcmd -S localhost -U sa -P "$SA_PASSWORD" -Q "SELECT 1" || exit 1

CMD ["/opt/mssql/bin/sqlservr"]
