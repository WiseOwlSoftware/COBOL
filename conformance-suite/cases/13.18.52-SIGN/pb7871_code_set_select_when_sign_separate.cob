      *>--- conformance-case
      *> id: pb7871_code_set_select_when_sign_separate
      *> rules: [SR-13.18.52.3-3, 2002-SR-13.16.50.2-3,
      *>     2014-SR-13.18.52.2-3]
      *> accept: {from: 2002}
      *> requires: [A.3-27, A.4.8]
      *> source-format: fixed
      *>---
      *> kb/Work PB7871. §2023:13.18.52.3 SR3 (§2002:13.16.50.2 SR3,
      *> §2014:13.18.52.2 SR3): "If the CODE-SET clause is specified in
      *> a file description entry, any signed numeric data description
      *> entries associated with that file description entry shall be
      *> described with the SIGN IS SEPARATE clause." The rule has no
      *> exception for record description entries with SELECT WHEN
      *> clauses: only the CODE-SET clause's own rule has one
      *> (§2023:13.18.13.3 SR3, "and no SELECT WHEN clauses are
      *> specified"). The signed item of the first entry has the
      *> clause, so the program is legal. Its image is the sign and
      *> three digits (GR6 a and b): the first record is A-012.
      *> Alphabet STANDARD-1 is ISO/IEC 646 and each record comes back
      *> as it was written.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7871A.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET AL1 IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb7871a.dat" ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F CODE-SET IS AL1.
       01  F-A SELECT WHEN F-IS-A.
           05  F-A-KEY PIC X.
               88  F-IS-A VALUE "A".
           05  F-A-NUM PIC S9(3) SIGN IS LEADING SEPARATE.
       01  F-B SELECT WHEN OTHER.
           05  F-B-TXT PIC X(5).
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT F
           MOVE "A" TO F-A-KEY
           MOVE -12 TO F-A-NUM
           WRITE F-A
           MOVE "Bwxyz" TO F-B
           WRITE F-B
           CLOSE F
           OPEN INPUT F
           READ F
           DISPLAY "[" F-B "]"
           READ F
           DISPLAY "[" F-B "]"
           CLOSE F
           STOP RUN.
