      *>--- conformance-case
      *> id: suite14-external-sharing-mode-differs
      *> rules: [GR-12.4.5.3-1, 2014-GR-12.4.4.3-1, 2002-GR-12.3.4.3-1]
      *> flag: {kind: syntax, at: {from: 2002}, why: "GR1 says what
      *>    every file control entry of an external file connector shall
      *>    have, a requirement on the source text"}
      *> control: suite14_external_file_same_entries
      *> requires: [A.4.7]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> NOT PORTABLE: the rule is a general rule, and of a general rule
      *> that could have been a syntax rule the standard says "An
      *> implementation may, but is not required to, flag violations of
      *> such rules" (§2023:4.2.2, §2014:3.2.1, §2002:3.1.1).
      *> §2014:12.4.4.3 GR1: "The same sharing mode."
      *> The first entry shares with all other, the second with read
      *> only.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WKDH2FI.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET AL IS NATIVE.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OPTIONAL EF
               ASSIGN TO "SUITEXTF"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS EK
               COLLATING SEQUENCE IS AL
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL.
       DATA DIVISION.
       FILE SECTION.
       FD EF IS EXTERNAL.
       01 ER.
          05 EK PIC X(4).
          05 ED PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT EF
           MOVE "KEY1DAT1" TO ER
           WRITE ER
           CALL "WKDH2FI2"
           STOP RUN.
       END PROGRAM WKDH2FI.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WKDH2FI2.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET AL IS NATIVE.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OPTIONAL EF ASSIGN TO "SUITEXTF"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS EK
               COLLATING SEQUENCE IS AL
<<             SHARING WITH READ ONLY
               LOCK MODE IS MANUAL.
       DATA DIVISION.
       FILE SECTION.
       FD EF IS EXTERNAL.
       01 ER.
          05 EK PIC X(4).
          05 ED PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           CLOSE EF
           OPEN INPUT EF
           READ EF NEXT
           DISPLAY ED
           CLOSE EF
           EXIT PROGRAM.
       END PROGRAM WKDH2FI2.
