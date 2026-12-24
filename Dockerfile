FROM public.ecr.aws/lambda/python:3.15 AS builder

RUN pip install --no-cache-dir poetry==2.5.3

COPY pyproject.toml poetry.lock ./
RUN poetry config virtualenvs.in-project true && \
    poetry install --only main --no-interaction --no-ansi --no-root
# Private packages (CodeArtifact): replace the RUN above with this. The token is a BuildKit
# secret, so it never ends up in an image layer. MYDOMAIN is your Poetry source name.
# RUN --mount=type=secret,id=codeartifact_token \
#     poetry config virtualenvs.in-project true && \
#     POETRY_HTTP_BASIC_MYDOMAIN_USERNAME=aws \
#     POETRY_HTTP_BASIC_MYDOMAIN_PASSWORD="$(cat /run/secrets/codeartifact_token)" \
#     poetry install --only main --no-interaction --no-ansi --no-root

FROM public.ecr.aws/lambda/python:3.15

# Offer hybrid post-quantum key exchange (X25519MLKEM768) first on outbound TLS. The base
# image's OpenSSL supports it, but Amazon Linux's default policy leaves it out. Classical
# X25519 stays as the fallback, so servers without post-quantum support work as before.
# Does nothing if the policy file changes shape or AWS adds ML-KEM itself.
RUN f=/etc/crypto-policies/back-ends/opensslcnf.config; \
    if [ -f "$f" ] && grep -q '^Groups = ' "$f" && ! grep -q 'MLKEM' "$f"; then \
      sed -i 's/^Groups = /Groups = *X25519MLKEM768:/' "$f"; \
    fi

# Lambda images run as a dedicated non-root runtime user provided by the base image.
COPY --from=builder /var/task/.venv/lib/python3.15/site-packages/ ${LAMBDA_TASK_ROOT}/
COPY app/ ${LAMBDA_TASK_ROOT}/app/

ENV PYTHONPATH="${PYTHONPATH}:${LAMBDA_TASK_ROOT}:${LAMBDA_TASK_ROOT}/app" \
    PYTHONUNBUFFERED=1

CMD ["app.lambda_handler.lambda_handler"]
