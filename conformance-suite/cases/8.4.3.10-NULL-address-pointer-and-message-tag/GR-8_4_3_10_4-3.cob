      *>--- conformance-case
      *> id: GR-8_4_3_10_4-3
      *> rules: [GR-8.4.3.10.4-3, GR-8.8.4.2.16-p1,
      *>    2014-GR-8.4.2.10.3-3, 2014-GR-8.8.4.1.1.12-p1]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:8.4.3.10.4 GR3 (NULL address pointer and message tag
      *> content). An output test: the program must translate and run at
      *> 2023 and DISPLAY exactly the lines its .out holds, the outcome
      *> the rule requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PNMAIN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PP1 USAGE PROGRAM-POINTER.
       01 PP2 USAGE PROGRAM-POINTER.
       PROCEDURE DIVISION.
           SET PP1 TO NULL.
           SET PP2 TO NULL.
           IF PP1 = NULL
               DISPLAY "PP1 IS NULL"
           ELSE
               DISPLAY "PP1 NOT NULL"
           END-IF.
           IF PP1 = PP2
               DISPLAY "PP1 EQUALS PP2"
           ELSE
               DISPLAY "PP1 DIFFERS PP2"
           END-IF.
           SET PP2 TO ADDRESS OF PROGRAM "PNSUB".
           IF PP2 = NULL
               DISPLAY "PP2 IS NULL"
           ELSE
               DISPLAY "PP2 NOT NULL"
           END-IF.
           IF PP1 = PP2
               DISPLAY "PP1 EQUALS PP2"
           ELSE
               DISPLAY "PP1 DIFFERS PP2"
           END-IF.
           CALL PP2.
           STOP RUN.
       END PROGRAM PNMAIN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PNSUB.
       PROCEDURE DIVISION.
           DISPLAY "IN PNSUB".
           GOBACK.
       END PROGRAM PNSUB.
