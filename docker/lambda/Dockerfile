FROM public.ecr.aws/amazonlinux/amazonlinux:2023

RUN dnf install -y golang

WORKDIR /build

COPY build.sh /build.sh
RUN chmod +x /build.sh

ENTRYPOINT ["/build.sh"]
