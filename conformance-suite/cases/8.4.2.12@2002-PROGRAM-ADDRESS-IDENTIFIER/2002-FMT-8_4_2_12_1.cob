      *>--- conformance-case
      *> id: 2002-FMT-8_4_2_12_1
      *> rules: [2002-FMT-8.4.2.12.1, 2014-FMT-8.4.2.1.1,
      *>    2014-FMT-8.4.2.13.1, 2002-GR-8.4.2.12.3-1,
      *>    2014-GR-8.4.2.13.3-1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:8.4.2.12.1 (Program-address-identifier). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PADDR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PP USAGE PROGRAM-POINTER.
       01 NM PIC X(7) VALUE "PADDSUB".
       PROCEDURE DIVISION.
           SET PP TO ADDRESS OF PROGRAM "PADDSUB"
           IF PP NOT = NULL
               DISPLAY "NOT NULL"
           END-IF
           CALL PP
           SET PP TO NULL
           SET PP TO ADDRESS OF PROGRAM NM
           IF PP NOT = NULL
               DISPLAY "NOT NULL 2"
           END-IF
           CALL PP
           STOP RUN.
       END PROGRAM PADDR.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PADDSUB.
       PROCEDURE DIVISION.
           DISPLAY "IN SUB"
           GOBACK.
       END PROGRAM PADDSUB.
