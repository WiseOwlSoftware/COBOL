- **D-PERFORM-WHEN-FILE-ENABLES — what a WHEN phrase that names a file or an open mode enables (§2023:14.9.28.4 GR14, GR17)**. An exception-checking PERFORM
  assumes "an implicit TURN directive for exception-name-1 or exception-name-2", and WHEN OTHER processes "only those exception conditions that are enabled at the point at which
  they are detected" (GR14). `WHEN EXCEPTION file-name-1` and `WHEN EXCEPTION INPUT | OUTPUT | I-O | EXTEND` have neither exception-name, so no rule says that they enable anything; yet GR17 runs the
  phrase when "an exception condition associated with a WHEN phrase is raised", and a condition is raised only where its checking is enabled (§2023:14.6.13.1.1).
  **Such a phrase enables, over imperative-statement-1, the EC-I-O conditions it can match and no others**: those of file-name-1, or those of a file that is open, or being opened, in
  the mode it names (§2023:14.9.49.4 GR6 a) to e), by which GR17 matches). As for a TURN of EC-I-O, EC-I-O-WARNING is not among them (§2023:7.3.25.4 GR3).
  *Why:* the phrase works in a program without a TURN directive, as `WHEN EC-I-O FILE file-name-1` does; and a condition of another file, or of a file in another mode, stays not enabled, so
  WHEN OTHER does not process it, the USE procedure of its file runs (§2023:14.9.49.4 GR6), and a fatal one is disposed of as D-FATAL-UNCHECKED says.
  *Consequence for nested PERFORMs:* the checking an outer phrase enables is in effect in the inner imperative-statement-1, as that of an exception-name is, so an inner WHEN OTHER processes
  a condition of the outer phrase's file or mode.
  The open mode that counts is the one the file has where the condition is detected, before any procedure runs.
  <!-- maintainers: Implemented by `TurnState.WithImplicitEnable`, `TurnState.EnabledInModes` and `CobolFile.CheckedInModes`. Witnesses: `conformance:cases/14.9.28-PERFORM/pb9242_when_open_mode_enables_no_other_mode` and `conformance:cases/14.9.28-PERFORM/pb9242_when_open_mode_enables_its_own_mode` (2023). -->
