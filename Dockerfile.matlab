FROM containers.mathworks.com/matlab-runtime:r2026b

ENV AGREE_TO_MATLAB_RUNTIME_LICENSE=yes

COPY src/build/leafgen_qsm_direct /usr/local/bin/leafgen_qsm_direct
RUN chmod 755 /usr/local/bin/leafgen_qsm_direct

WORKDIR /workspace
ENTRYPOINT ["/usr/local/bin/leafgen_qsm_direct"]
