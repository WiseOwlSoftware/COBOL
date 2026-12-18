      *>--- conformance-case
      *> id: 2002-SR-14_8_27_2-3-legal
      *> rules: [2002-SR-14.8.27.2-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.27.2 SR3 (PERFORM statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PERFLIT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 I    PIC 99 VALUE 0.
       01 S    PIC 99 VALUE 0.
       01 C    PIC 99 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-PARA.
           PERFORM VARYING I FROM 1 BY 2 UNTIL I > 7
               ADD I TO S
           END-PERFORM
           DISPLAY I
           DISPLAY S
           PERFORM 3 TIMES
               ADD 1 TO C
           END-PERFORM
           DISPLAY C
           STOP RUN.
