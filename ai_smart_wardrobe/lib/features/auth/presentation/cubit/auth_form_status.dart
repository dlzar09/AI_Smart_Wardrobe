/// Lifecycle of the sign-in / sign-up forms.
enum AuthFormStatus { editing, submitting, success, failure }

/// Where to go after a successful authentication.
enum AuthDestination { home, setup }
