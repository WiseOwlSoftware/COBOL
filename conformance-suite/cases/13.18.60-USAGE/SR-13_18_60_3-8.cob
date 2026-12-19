      *>--- conformance-case
      *> id: SR-13_18_60_3-8
      *> rules: [SR-13.18.60.3-8]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.60.3 SR8 (USAGE clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> SET format 9 sends a program-pointer (§2023:14.9.39.3 SR21):
      *> ADDRESS OF PROGRAM (8.4.3.11), not the ENTRY extension.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPGM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  PP1  USAGE PROGRAM-POINTER.
       01  PP2  USAGE PROGRAM-POINTER.
       PROCEDURE DIVISION.
           SET PP1 TO NULL
           IF PP1 = NULL
              DISPLAY "PP1 IS NULL"
           END-IF
           SET PP1 TO ADDRESS OF PROGRAM "SUBPGM"
           IF PP1 NOT = NULL
              DISPLAY "PP1 SET"
           END-IF
           CALL PP1
           SET PP2 TO PP1
           IF PP2 = PP1
              DISPLAY "PP2 EQUALS PP1"
           END-IF
           INITIALIZE PP2
           IF PP2 = NULL
              DISPLAY "PP2 IS NULL"
           END-IF
           STOP RUN.
       END PROGRAM MAINPGM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBPGM.
       PROCEDURE DIVISION.
           DISPLAY "IN SUBPGM"
           GOBACK.
       END PROGRAM SUBPGM.
