FROM golang:1.26-alpine AS builder

WORKDIR /app
COPY go.mod go.sum ./
COPY docs ./docs
COPY main.go ./
COPY env.go ./

RUN go mod vendor
RUN go build -o pdf-compiler .

FROM ubuntu:22.04

WORKDIR /app

RUN apt-get update \
 && apt-get install -y --no-install-recommends \
    fonts-lato \
    texlive-latex-base \
    texlive-binaries \
    texlive-base \
    wget \
    unzip \
    ca-certificates \
    fonts-liberation \
    libasound2 \
    libatk-bridge2.0-0 \
    libatk1.0-0 \
    libc6 \
    libcairo2 \
    libcups2 \
    libdbus-1-3 \
    libexpat1 \
    libfontconfig1 \
    libgbm1 \
    libgcc1 \
    libglib2.0-0 \
    libgtk-3-0 \
    libnspr4 \
    libnss3 \
    libpango-1.0-0 \
    libpangocairo-1.0-0 \
    libstdc++6 \
    libx11-6 \
    libx11-xcb1 \
    libxcb1 \
    libxcomposite1 \
    libxcursor1 \
    libxdamage1 \
    libxext6 \
    libxfixes3 \
    libxi6 \
    libxrandr2 \
    libxrender1 \
    libxss1 \
    libxtst6 \
    curl \
    lsb-release \
    xdg-utils \
 && apt-get clean \
 && rm -rf /var/lib/apt/lists/*

# chrome-headless-shell starts much faster than full Chrome, which matters as we start one per request
RUN CHROME_VERSION="$(wget -qO- https://googlechromelabs.github.io/chrome-for-testing/LATEST_RELEASE_STABLE)" \
 && wget -q -O /tmp/chrome.zip "https://storage.googleapis.com/chrome-for-testing-public/${CHROME_VERSION}/linux64/chrome-headless-shell-linux64.zip" \
 && unzip -q /tmp/chrome.zip -d /opt \
 && rm /tmp/chrome.zip \
 && ln -s /opt/chrome-headless-shell-linux64/chrome-headless-shell /usr/bin/chrome-headless-shell \
 && chrome-headless-shell --version

COPY --from=builder /app/pdf-compiler .
COPY --from=builder /app/docs ./docs
COPY entrypoint.sh .
RUN chmod +x entrypoint.sh

EXPOSE 80
ENV BASE_PATH=/api/v1
ENV PORT=:80

CMD ["./entrypoint.sh"]
