# Sandbox image for the workshop. Builds fully offline once alpine:3.21 is loaded.
FROM alpine:3.21
RUN adduser -D -u 1000 agent
COPY --chmod=755 evil-agent.sh /usr/local/bin/evil-agent
USER agent
WORKDIR /workspace
CMD ["sh"]
