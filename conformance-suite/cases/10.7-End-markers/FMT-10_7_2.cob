      *>--- conformance-case
      *> id: FMT-10_7_2
      *> rules: [FMT-10.7.2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:10.7.2 (End markers). An output test: the program must
      *> translate and run at 2023 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ENDMARK.
       PROCEDURE DIVISION.
           DISPLAY "OUTER START"
           CALL "INNERP"
           DISPLAY "OUTER END"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNERP.
       PROCEDURE DIVISION.
           DISPLAY "INNER"
           EXIT PROGRAM.
       END PROGRAM INNERP.
       END PROGRAM ENDMARK.
