      *>--- conformance-case
      *> id: SR-14_9_28_3-6
      *> rules: [SR-14.9.28.3-6]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.28.3 SR6 (PERFORM statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PERFBY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 I PIC 99 VALUE 0.
       01 J PIC 99 VALUE 0.
       01  I-E PIC Z9.
       01  J-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           PERFORM VARYING I FROM 1 BY 3 UNTIL I > 10
               MOVE I TO I-E
               DISPLAY "I=" I-E
           END-PERFORM
           PERFORM VARYING J FROM 9 BY -2 UNTIL J < 2
               MOVE J TO J-E
               DISPLAY "J=" J-E
           END-PERFORM
           STOP RUN.
