# ครูคณิต KK — โปรแกรมทำหนังสือรวมโจทย์ บน Synology DS725+ (x86_64)
FROM debian:bookworm-slim

ENV DEBIAN_FRONTEND=noninteractive \
    LANG=C.UTF-8 \
    TZ=Asia/Bangkok

# XeLaTeX + TikZ + ฟอนต์คณิต (Computer Modern / Latin Modern) + ฟอนต์ไทยสำรอง
RUN apt-get update && apt-get install -y --no-install-recommends \
      texlive-xetex texlive-latex-recommended texlive-latex-extra \
      texlive-pictures texlive-fonts-recommended texlive-lang-other \
      texlive-science lmodern fonts-thai-tlwg fontconfig \
      python3 python3-pip nodejs npm socat tini tzdata ca-certificates \
    && rm -rf /var/lib/apt/lists/*

COPY entrypoint.sh /usr/local/bin/entrypoint.sh
RUN chmod +x /usr/local/bin/entrypoint.sh

WORKDIR /app
EXPOSE 8765
ENTRYPOINT ["/usr/bin/tini", "--", "/usr/local/bin/entrypoint.sh"]
