# Security Policy

## Supported Versions

We release patches for security vulnerabilities. Which versions are eligible for receiving such patches depends on the CVSS v3.0 Rating:

| Version | Supported          |
| ------- | ------------------ |
| latest  | :white_check_mark: |
| < 1.40  | :x:                |

## Reporting a Vulnerability

We take the security of Docker Slim seriously. If you believe you have found a security vulnerability in Docker Slim, please report it to us as described below.

### How to Report a Security Vulnerability

**Please do not report security vulnerabilities through public GitHub issues.**

Instead, please report them via email to security@docker-slim.com. If possible, encrypt your message with our PGP key.

You should receive a response within 48 hours. If for some reason you do not, please follow up via email to ensure we received your original message.

Please include the requested information listed below (as much as you can provide) to help us better understand the nature and scope of the possible issue:

* Type of issue (e.g., buffer overflow, SQL injection, cross-site scripting, etc.)
* Full paths of source file(s) related to the manifestation of the issue
* The location of the affected source code (tag/branch/commit or direct URL)
* Any special configuration required to reproduce the issue
* Step-by-step instructions to reproduce the issue
* Proof-of-concept or exploit code (if possible)
* Impact of the issue, including how an attacker might exploit the issue

This information will help us triage your report more quickly.

## Security Measures

### Code Security

* All code changes go through pull request review
* Automated security scanning with gosec and nancy
* Dependency vulnerability scanning
* Regular security audits
* Static code analysis

### Runtime Security

* Minimal container privileges
* Secure defaults for all configurations
* No hardcoded credentials or secrets
* Encrypted communication channels where applicable
* Input validation and sanitization

### Dependency Management

* Regular dependency updates
* Automated vulnerability scanning with Dependabot
* Use of minimal dependencies
* Verification of dependency integrity

## Security Best Practices for Users

1. **Keep Docker Slim Updated**: Always use the latest version to ensure you have the latest security patches.

2. **Scan Your Images**: Use Docker Slim's security scanning capabilities to identify vulnerabilities in your container images.

3. **Follow Least Privilege**: Run containers with minimal required privileges.

4. **Regular Updates**: Keep your base images and dependencies updated.

5. **Secure Configuration**: Review and adjust security configurations based on your requirements.

6. **Monitor and Audit**: Regularly monitor and audit your containerized applications.

## Security Updates

Security updates will be released as soon as possible after a vulnerability is discovered and verified. Updates will be announced through:

* GitHub Security Advisories
* Release notes
* Project mailing list (if applicable)

## Compliance

Docker Slim aims to comply with industry security standards and best practices including:

* OWASP Top 10
* CIS Docker Benchmark
* NIST Cybersecurity Framework

## Contact

For any security-related questions or concerns, please contact:
* Email: security@docker-slim.com
* Security Team: [GitHub Security](https://github.com/docker-slim/docker-slim/security)

## Acknowledgments

We thank the security research community for responsibly disclosing vulnerabilities and working with us to keep Docker Slim secure.