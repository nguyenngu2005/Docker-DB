# SQL Server 2019 (Linux)
FROM mcr.microsoft.com/mssql/server:2019-latest

# ====== Required envs (override ở Railway Variables cho an toàn) ======
ENV ACCEPT_EULA=Y \
    MSSQL_PID=Express \
    SA_PASSWORD="N1234567890@" \
    MEM_LIMIT_MB=768

# ====== Tuning & permission ======
USER root
# Thư mục dữ liệu & cấu hình
RUN mkdir -p /var/opt/mssql && \
    chown -R mssql:mssql /var/opt/mssql

# Giới hạn bộ nhớ qua mssql.conf
# (Có thể override bằng cách set MEM_LIMIT_MB trong Variables)
RUN bash -lc 'printf "[memory]\nmemorylimitmb = %s\n" "${MEM_LIMIT_MB}" > /var/opt/mssql/mssql.conf' && \
    chown mssql:mssql /var/opt/mssql/mssql.conf

# Một số hệ thống cần tăng file handles (an toàn để có sẵn)
RUN echo "fs.file-max = 65536" >> /etc/sysctl.conf

# Khai báo mount point để Railway/Container platform map Volume vào
VOLUME ["/var/opt/mssql"]

USER mssql
EXPOSE 1433

# Healthcheck đơn giản (đợi SQL lên rồi query SELECT 1)
HEALTHCHECK --interval=30s --timeout=5s --start-period=60s --retries=5 \
  CMD /opt/mssql-tools/bin/sqlcmd -S localhost -U sa -P "$SA_PASSWORD" -Q "SELECT 1" || exit 1

CMD ["/opt/mssql/bin/sqlservr"]
