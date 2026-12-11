      *>--- conformance-case
      *> id: pb6488-s2-sd-in-io-2002
      *> rules: [2002-SR-13.3.5.2-3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> PB6488 S2: the 2002 counterpart of g2-sd-close-lock, the same program. At --std 2002 the message cites this
      *> edition's own clause (checked with cite.py --check in §2002), never the §2023 one.
      *> §2002:13.3.5.2 SR3 - "File-name-1 shall not be specified in an
      *> input-output statement." S is the file-name of an SD entry;
      *> the statement "CLOSE S WITH LOCK" (CLOSE ... WITH LOCK, a CLOSE form of 2002 (§2002:14.8.6.1)) is one of the
      *> input-output statements §2002:9.1.12 names, so the case is
      *> refused at 2002 (COBOL1692). Why it can fail: the statement is
      *> accepted against the sort file, or another code is reported.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P6488S2SDINIO2002.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT S ASSIGN TO "g2sd01.tmp".
       DATA DIVISION.
       FILE SECTION.
       SD  S.
       01  S-REC.
           05 S-KEY PIC X(4).
       PROCEDURE DIVISION.
       MAIN.
           CLOSE S WITH LOCK.
           DISPLAY "COMPILED".
           STOP RUN.
       END PROGRAM P6488S2SDINIO2002.
