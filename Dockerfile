FROM ubuntu:20.04
ARG HADOOP_VERSION=3.4.2
# Variables de entorno
ENV JAVA_HOME=/usr/lib/jvm/java-11-openjdk-amd64
ENV HADOOP_HOME=/usr/local/hadoop
ENV HADOOP_CONF_DIR=${HADOOP_HOME}/etc/hadoop
ENV PATH=${PATH}:${HADOOP_HOME}/bin:${HADOOP_HOME}/sbin


# Instalamos java (openjdk-11-jdk ssh rsync wget curl net-tools)
RUN apt-get update && \
    apt-get install -y --no-install-recommends \
        openjdk-11-jdk-headless \
        openssh-client \
        openssh-server \
        rsync \
        wget \
        curl \
        net-tools \
        ca-certificates && \
    rm -rf /var/lib/apt/lists/*

# creamos o usuario hadoop
RUN groupadd --gid 1000 hadoop && \
    useradd  --uid 1000 --gid 1000 --create-home --shell /bin/bash hadoop

# Especificamos o directorio de traballo (/home/hadoop)
WORKDIR /home/hadoop

# Descargamos e descomprimos o https://downloads.apache.org/hadoop/common/hadoop-$HADOOP_VERSION/hadoop-$HADOOP_VERSION-lean.tar.gz
# en /usr/local, renomeamos a /usr/local/hadoop
RUN wget -q -O /tmp/hadoop-${HADOOP_VERSION}.tar.gz https://downloads.apache.org/hadoop/common/hadoop-${HADOOP_VERSION}/hadoop-${HADOOP_VERSION}.tar.gz && \
    tar -xzf /tmp/hadoop-${HADOOP_VERSION}.tar.gz -C /usr/local/ && \
    mv /usr/local/hadoop-${HADOOP_VERSION} /usr/local/hadoop && \
    rm /tmp/hadoop-${HADOOP_VERSION}.tar.gz && \
    chown -R hadoop:hadoop /usr/local/hadoop

# Crea os dir como root pero co dono correcto hadoop:hadoop (máis fiable ca usar ~)
RUN install -d -o hadoop -g hadoop /home/hadoop/namenode /home/hadoop/datanode

# Copiar archivos de configuración de Hadoop
COPY conf/core-site.xml $HADOOP_HOME/etc/hadoop/
COPY conf/hdfs-site.xml $HADOOP_HOME/etc/hadoop/
COPY conf/mapred-site.xml $HADOOP_HOME/etc/hadoop/
COPY conf/yarn-site.xml $HADOOP_HOME/etc/hadoop/


# Cambiamos a usuario hadoop
USER hadoop

# Configuramos o ssh
RUN mkdir -p ~/.ssh && \
    ssh-keygen -t rsa -P "" -f ~/.ssh/id_rsa && \
    cat ~/.ssh/id_rsa.pub >> ~/.ssh/authorized_keys && \
    chmod 700 ~/.ssh && \
    chmod 600 ~/.ssh/authorized_keys


# Espoñemos os portos necesarios
EXPOSE 22 9870 8020 8088 8042

CMD bash
