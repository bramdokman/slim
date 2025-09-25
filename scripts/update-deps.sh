#!/bin/bash

# Script to update dependencies to their latest secure versions
# This helps fix known vulnerabilities

echo "Updating Go module dependencies..."

# Update critical dependencies with known vulnerabilities
go get -u github.com/docker/docker@v24.0.7+incompatible
go get -u github.com/gorilla/websocket@v1.5.1
go get -u golang.org/x/net@latest
go get -u golang.org/x/sys@latest
go get -u k8s.io/api@v0.29.0
go get -u k8s.io/apimachinery@v0.29.0
go get -u k8s.io/cli-runtime@v0.29.0
go get -u k8s.io/client-go@v0.29.0
go get -u github.com/sirupsen/logrus@v1.9.3
go get -u github.com/google/go-containerregistry@v0.17.0

# Update test dependencies
go get -u github.com/stretchr/testify@v1.8.4

# Tidy up the module
go mod tidy

echo "Dependencies updated successfully!"