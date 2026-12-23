      *>--- conformance-case
      *> id: 2002-GR-14_8_32_3-2
      *> rules: [2002-GR-14.8.32.3-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.32.3 GR2 (RETURN statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RETSHR.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SORT-FILE ASSIGN TO "SORTWK".
       DATA DIVISION.
       FILE SECTION.
       SD  SORT-FILE.
       01  SR-A.
           05 SR-KEY  PIC X(4).
           05 SR-DATA PIC X(6).
       01  SR-B.
           05 SR-B1   PIC X(2).
           05 SR-B2   PIC X(8).
       PROCEDURE DIVISION.
       MAIN-PARA.
           SORT SORT-FILE ON ASCENDING KEY SR-KEY
               INPUT PROCEDURE IS IN-PROC
               OUTPUT PROCEDURE IS OUT-PROC.
           STOP RUN.
       IN-PROC.
           MOVE "BBBBSECOND" TO SR-A.
           RELEASE SR-A.
           MOVE "AAAAFIRST1" TO SR-A.
           RELEASE SR-A.
       OUT-PROC.
           RETURN SORT-FILE
               AT END DISPLAY "NO RECORD"
           END-RETURN.
           DISPLAY SR-B1 "/" SR-B2.
           RETURN SORT-FILE
               AT END DISPLAY "NO RECORD"
           END-RETURN.
           DISPLAY SR-B1 "/" SR-B2.
