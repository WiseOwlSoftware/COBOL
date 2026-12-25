      *>--- conformance-case
      *> id: SR-14_9_39_3-21
      *> rules: [SR-14.9.39.3-21, 2014-SR-14.9.35.2-21,
      *>    2014-SR-8.8.4.1.1-10, GR-8.5.2.15-p1, 2014-GR-8.5.2.13-p1]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:14.9.39.3 SR21 (SET statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> SET format 9 sends a program-pointer (§2023:14.9.39.3 SR21):
      *> ADDRESS OF PROGRAM (8.4.3.11), not the ENTRY extension.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETPP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  PP-A USAGE PROGRAM-POINTER.
       01  PP-B USAGE PROGRAM-POINTER.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET PP-A TO ADDRESS OF PROGRAM "SETPP"
           SET PP-B TO NULL
           IF PP-B = NULL
               DISPLAY "B NULL"
           ELSE
               DISPLAY "B NOT NULL"
           END-IF
           SET PP-B TO PP-A
           IF PP-B = PP-A
               DISPLAY "B EQ A"
           ELSE
               DISPLAY "B NE A"
           END-IF
           IF PP-B NOT = NULL
               DISPLAY "B SET"
           ELSE
               DISPLAY "B STILL NULL"
           END-IF
           STOP RUN.
       END PROGRAM SETPP.
