      *>--- conformance-case
      *> id: 2002-SR-7_2_2-9
      *> rules: [2002-SR-7.2.2-9]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:7.2.2 SR9 (Compiler directives). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IMPTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  IMP PIC X(3) VALUE "IMP".
       PROCEDURE DIVISION.
           DISPLAY IMP
           MOVE "ABC" TO IMP
           DISPLAY IMP
           STOP RUN.
