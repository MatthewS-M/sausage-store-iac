FROM golang:1.22-alpine AS builder

WORKDIR /app

COPY go.mod go.sum ./

# Cached until go.mod/go.sum change
RUN go mod download

COPY . .

RUN CGO_ENABLED=0 GOOS=linux go build -a -installsuffix cgo -o main .

FROM alpine:3.20

WORKDIR /app

COPY --from=builder /app/main .

EXPOSE 8080

# Non-root, required by Pod Security restricted
USER 65532:65532

CMD ["./main"] 