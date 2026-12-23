      *>--- conformance-case
      *> id: pb7871-code-set-select-when-not-separate
      *> rules: [SR-13.18.52.3-3, 2002-SR-13.16.50.2-3,
      *>     2014-SR-13.18.52.2-3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7871. §2023:13.18.52.3 SR3 (§2002:13.16.50.2 SR3,
      *> §2014:13.18.52.2 SR3): "If the CODE-SET clause is specified in
      *> a file description entry, any signed numeric data description
      *> entries associated with that file description entry shall be
      *> described with the SIGN IS SEPARATE clause." The rule has no
      *> exception for record description entries with SELECT WHEN
      *> clauses: only the CODE-SET clause's own rule has one
      *> (§2023:13.18.13.3 SR3, "and no SELECT WHEN clauses are
      *> specified"). PIC S9(4) SIGN IS LEADING, without the SEPARATE
      *> phrase, in the first entry. REFUSED. The control is
      *> pb7871_code_set_select_when_sign_separate.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7871C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET AL1 IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb7871c.dat" ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F CODE-SET IS AL1.
       01  F-A SELECT WHEN F-IS-A.
           05  F-A-KEY PIC X.
               88  F-IS-A VALUE "A".
           05  F-A-NUM PIC S9(4) SIGN IS LEADING.
       01  F-B SELECT WHEN OTHER.
           05  F-B-TXT PIC X(5).
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "OK"
           STOP RUN.
