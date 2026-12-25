      *>--- conformance-case
      *> id: FMT-11_4_2
      *> rules: [FMT-11.4.2, GR-11.1-p2, GR-11.4.1-p1, FMT-12.3.8.2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:11.4.2 (FACTORY paragraph). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. Counter.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
       FACTORY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CNT PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       METHOD-ID. Bump.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01  CNT-E PIC X.
       PROCEDURE DIVISION.
           ADD 1 TO CNT
           MOVE CNT TO CNT-E
           DISPLAY "COUNT " CNT-E.
       END METHOD Bump.
       END FACTORY.
       END CLASS Counter.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MainProg.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Counter.
       PROCEDURE DIVISION.
           INVOKE Counter "Bump"
           INVOKE Counter "Bump"
           STOP RUN.
       END PROGRAM MainProg.
