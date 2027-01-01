## Decision
Reuse the existing navigation, palette, modal controls and Worker channels. Keep the gateway lifetime under the desktop event loop. Derive elapsed time from a monotonic clock and count active sessions from the worker snapshot. No enumeration of external processes or guessed PID and memory values.
