FROM dyalog/dyalog:20.0 AS dyalog
FROM busybox:1.37-musl AS busybox

# The runner only needs the interpreter, so it runs on a minimal image with the same Debian release as Dyalog's image.
FROM gcr.io/distroless/cc-debian13

ARG DYALOG=/opt/mdyalog/20.0/64/unicode
COPY --from=busybox /bin/busybox /bin/busybox
RUN ["/bin/busybox", "--install", "-s", "/bin"]
COPY --from=dyalog /lib/x86_64-linux-gnu/libtinfo.so.6 /lib/x86_64-linux-gnu/
COPY --from=dyalog ${DYALOG}/dyalog ${DYALOG}/aplunicd.ini ${DYALOG}/LICENSE /opt/dyalog/
COPY --from=dyalog ${DYALOG}/aplkeys /opt/dyalog/aplkeys
COPY --from=dyalog ${DYALOG}/apltrans /opt/dyalog/apltrans
COPY --from=dyalog ${DYALOG}/StartupSession/Dyalog/Array.apln /opt/dyalog/StartupSession/Dyalog/
ENV PATH=/opt/dyalog:/bin:/usr/bin

WORKDIR /opt/test-runner
COPY bin/run.sh bin/run.apls bin/
COPY APLSource APLSource/
ENTRYPOINT ["/opt/test-runner/bin/run.sh"]
