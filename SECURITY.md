# Security Policy

## Supported Versions

We actively support the following versions with security updates:

| Version | Supported          |
| ------- | ------------------ |
| 1.40.x  | :white_check_mark: |
| 1.39.x  | :white_check_mark: |
| < 1.39  | :x:                |

## Reporting a Vulnerability

We take security vulnerabilities seriously. Please follow responsible disclosure:

### How to Report

1. **DO NOT** open a public GitHub issue for security vulnerabilities
2. Email security reports to: security@slimtoolkit.org
3. Include detailed steps to reproduce the vulnerability
4. Provide any proof-of-concept code if available

### What to Include

- Description of the vulnerability
- Steps to reproduce
- Affected versions
- Potential impact assessment
- Suggested fix (if available)

### Response Timeline

- **Initial Response**: Within 48 hours
- **Vulnerability Assessment**: Within 7 days
- **Fix Development**: Within 30 days for critical issues
- **Public Disclosure**: After fix is available and deployed

## Security Measures

### Dependency Management

- All dependencies are regularly scanned for vulnerabilities
- Automated dependency updates for security patches
- Use of `govulncheck` for Go vulnerability scanning

### Container Security

- Minimal attack surface through layer reduction
- Security profile generation (Seccomp, AppArmor)
- Regular security audits of generated containers

### Build Security

- Signed releases with GPG keys
- Reproducible builds
- Secure build pipeline with integrity checks

## Security Best Practices

### For Users

1. Always use the latest stable version
2. Regularly update dependencies
3. Enable security profiles when available
4. Monitor for security advisories
5. Use minimal base images
6. Implement least privilege principles

### For Contributors

1. Follow secure coding practices
2. Use static analysis tools
3. Test security-related changes thoroughly
4. Keep dependencies up to date
5. Review code changes for security implications

## Security Tools Integration

- `govulncheck` for Go vulnerability scanning
- Static code analysis with security rules
- Container scanning for generated images
- Automated security testing in CI/CD

## Acknowledgments

We appreciate security researchers who responsibly disclose vulnerabilities.
Acknowledged contributors will be listed here (with permission).

## Contact

For security-related questions or concerns:
- Email: security@slimtoolkit.org
- Security team lead: @security-team

---

*This security policy is subject to updates. Please check regularly for changes.*