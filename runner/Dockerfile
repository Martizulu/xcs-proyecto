FROM ghcr.io/actions/actions-runner:latest

COPY --chown=runner:runner entrypoint.sh /entrypoint.sh

USER runner
ENTRYPOINT ["/entrypoint.sh"]
