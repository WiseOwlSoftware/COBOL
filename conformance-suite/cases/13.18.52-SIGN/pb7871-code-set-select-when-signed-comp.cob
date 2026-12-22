      *>--- conformance-case
      *> id: pb7871-code-set-select-when-signed-comp
      *> rules: [SR-13.18.52.3-3, 2002-SR-13.16.50.2-3,
      *>     2014-SR-13.18.52.2-3, SR-13.18.52.3-2]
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
      *> specified"). PIC S9(4) COMP is a signed numeric data
      *> description entry too (GR7: an item "whose picture
      *> character-string contains the symbol 'S' is a signed item"),
      *> and the rule says "any". SR2 permits the SIGN clause for usage
      *> display and national only, so no signed item of another usage
      *> can be described as SR3 requires. REFUSED. The control, the
      *> same shape with PIC 9(4) COMP, is
      *> select_when_code_set_mixed_usage.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7871D.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET AL1 IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb7871d.dat" ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F CODE-SET IS AL1.
       01  F-A SELECT WHEN F-IS-A.
           05  F-A-KEY PIC X.
               88  F-IS-A VALUE "A".
           05  F-A-NUM PIC S9(4) COMP.
       01  F-B SELECT WHEN OTHER.
           05  F-B-TXT PIC X(5).
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "OK"
           STOP RUN.
