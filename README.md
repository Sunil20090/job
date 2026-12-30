# job

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

```mermaid
flowchart TB
    u[UserClient] --> |Created|p[Problem]
    p[PROBLEM] --> |Acceptance|b[TASK]
    p[PROBLEM] --> |Reject|e([END])
    b[Task] -->|Assign| j[JOB - job id]
    j[JOB - job id\nend-date\nwork progress status] --> c[Chat]
    j --> m[Mail]

```