      *>--- conformance-case
      *> id: FMT-8_4_3_13_2
      *> rules: [FMT-8.4.3.13.2, GR-8.5.2.15-p1, FMT-8.4.3.1.2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:8.4.3.13.2 (Program-address-identifier). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PP USAGE PROGRAM-POINTER.
       01 PNAME PIC X(6) VALUE "SUBPRG".
       PROCEDURE DIVISION.
           SET PP TO ADDRESS OF PROGRAM "SUBPRG"
           IF PP NOT = NULL
               DISPLAY "NOT NULL"
           END-IF
           CALL PP
           SET PP TO NULL
           SET PP TO ADDRESS OF PROGRAM PNAME
           IF PP NOT = NULL
               DISPLAY "NOT NULL AGAIN"
           END-IF
           CALL PP
           STOP RUN.
       END PROGRAM MAINPROG.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBPRG.
       PROCEDURE DIVISION.
           DISPLAY "IN SUBPRG"
           GOBACK.
       END PROGRAM SUBPRG.
