      *>--- conformance-case
      *> id: 2002-SR-8_4_5-p4
      *> rules: [2002-SR-8.4.5-p4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.4.5 p4 (References). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTER.
       PROCEDURE DIVISION.
       MAIN-PARA.
           PERFORM SHOW-IT
           CALL "INNER"
           STOP RUN.
       SHOW-IT.
           DISPLAY "OUTER SHOW-IT".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNER.
       PROCEDURE DIVISION.
       MAIN-PARA.
           PERFORM SHOW-IT
           GOBACK.
       SHOW-IT.
           DISPLAY "INNER SHOW-IT".
       END PROGRAM INNER.
       END PROGRAM OUTER.
