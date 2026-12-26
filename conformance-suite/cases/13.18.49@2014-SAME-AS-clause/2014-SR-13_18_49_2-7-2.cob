      *>--- conformance-case
      *> id: 2014-SR-13_18_49_2-7-2
      *> rules: [2014-SR-13.18.49.2-7, 2002-SR-13.16.47.2-7,
      *>    SR-13.18.49.3-7, 2002-SR-13.16.47.2-8,
      *>    2014-SR-13.18.49.2-8, SR-13.18.49.3-8]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:13.18.49.2 SR7 (SAME AS clause). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r13 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SA7S.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "sa7.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 FREC.
          05 FA PIC X(3).
       WORKING-STORAGE SECTION.
       01 WF SAME AS FREC.
       LOCAL-STORAGE SECTION.
       01 LS-REC.
          05 LA PIC X(2).
       01 LS-COPY SAME AS LS-REC.
       LINKAGE SECTION.
       01 LK-REC.
          05 KA PIC X(4).
       01 LK-COPY SAME AS LK-REC.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "abc" TO FA OF WF.
           MOVE "de" TO LA OF LS-COPY.
           DISPLAY "[" WF "][" LS-COPY "]".
           STOP RUN.
