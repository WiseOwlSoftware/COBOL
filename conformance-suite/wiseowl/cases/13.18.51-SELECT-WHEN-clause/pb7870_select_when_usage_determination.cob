      *>--- conformance-case
      *> id: pb7870_select_when_usage_determination
      *> rules: [SR-13.18.51.3-4, 2002-SR-13.16.49.2-4,
      *>     2014-SR-13.18.51.2-4]
      *> accept: {from: 2002}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7870. §2023:13.18.51.3 SR4 (§2002:13.16.49.2 SR4,
      *> §2014:13.18.51.2 SR4): "For a given file description entry,
      *> all instances of condition-name-1 shall be associated with a
      *> conditional variable defined at the same position in the
      *> record, with the same usage, and with the same size." The rule
      *> does not say whether two USAGE phrases of one representation
      *> are one usage: WiseOwl COBOL's reading is docs/conformance
      *> D-SELECT-WHEN-USAGE. SIGNED and UNSIGNED are phrases of one
      *> usage, BINARY-LONG, so this pair agrees and the program prints
      *> OK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7870K.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb7870k.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  F-A SELECT WHEN IS-A.
           05  A-K USAGE BINARY-LONG SIGNED.
                   88  IS-A VALUE 1.
           05  A-REST PIC X(8).
       01  F-B SELECT WHEN IS-B.
           05  B-K USAGE BINARY-LONG UNSIGNED.
                   88  IS-B VALUE 2.
           05  B-REST PIC X(8).
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "OK"
           STOP RUN.
