      *>--- conformance-case
      *> id: 2002-SR-14_8_27_2-7
      *> rules: [2002-SR-14.8.27.2-7]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.27.2 SR7 (PERFORM statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PERFBY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 I PIC 99 VALUE 0.
       01 J PIC 99 VALUE 0.
       01 N PIC 9 VALUE 0.
       01 M PIC 9 VALUE 0.
       01  I-E PIC Z9.
       01  N-E PIC X.
       01  J-E PIC Z9.
       01  M-E PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           PERFORM VARYING I FROM 1 BY 3 UNTIL I > 10
               ADD 1 TO N
           END-PERFORM
           MOVE I TO I-E
           DISPLAY "I=" I-E
           MOVE N TO N-E
           DISPLAY "N=" N-E
           PERFORM VARYING J FROM 9 BY -2 UNTIL J < 2
               ADD 1 TO M
           END-PERFORM
           MOVE J TO J-E
           DISPLAY "J=" J-E
           MOVE M TO M-E
           DISPLAY "M=" M-E
           STOP RUN.
