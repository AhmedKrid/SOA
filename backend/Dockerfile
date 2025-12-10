FROM eclipse-temurin:17-jre-alpine

# Install WildFly
ENV WILDFLY_VERSION=27.0.1.Final
ENV JBOSS_HOME=/opt/wildfly

RUN apk add --no-cache curl && \
    curl -O https://github.com/wildfly/wildfly/releases/download/${WILDFLY_VERSION}/wildfly-${WILDFLY_VERSION}.tar.gz && \
    tar xf wildfly-${WILDFLY_VERSION}.tar.gz && \
    mv wildfly-${WILDFLY_VERSION} ${JBOSS_HOME} && \
    rm wildfly-${WILDFLY_VERSION}.tar.gz && \
    apk del curl

# Add admin user
RUN ${JBOSS_HOME}/bin/add-user.sh admin admin123 --silent

# Copy WAR file
COPY target/partysnap.war ${JBOSS_HOME}/standalone/deployments/

# Expose ports
EXPOSE 8080 9990

# Start WildFly
CMD ["/opt/wildfly/bin/standalone.sh", "-b", "0.0.0.0", "-bmanagement", "0.0.0.0"]
