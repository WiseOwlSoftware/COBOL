      *>--- conformance-case
      *> id: 2002-SR-14_8_47_2-11
      *> rules: [2002-SR-14.8.47.2-11]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.47.2 SR11 (WRITE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WRFN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OUT-FILE ASSIGN TO "WRFNDAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  OUT-FILE.
       01  OUT-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-REC PIC X(10).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT OUT-FILE
           WRITE OUT-REC FROM FUNCTION UPPER-CASE("hello")
           WRITE OUT-REC FROM FUNCTION REVERSE("abc")
           CLOSE OUT-FILE
           OPEN INPUT OUT-FILE
           READ OUT-FILE INTO WS-REC
           DISPLAY "[" WS-REC "]"
           READ OUT-FILE INTO WS-REC
           DISPLAY "[" WS-REC "]"
           CLOSE OUT-FILE
           STOP RUN.
