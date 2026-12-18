      *>--- conformance-case
      *> id: 2002-GR-14_8_5_3-11
      *> rules: [2002-GR-14.8.5.3-11]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.5.3 GR11 (CANCEL statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PP USAGE PROGRAM-POINTER.
       PROCEDURE DIVISION.
           SET PP TO ENTRY "SUBP"
           CALL PP
           CALL PP
           CANCEL "SUBP"
           SET PP TO ENTRY "SUBP"
           CALL PP
           DISPLAY "DONE"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CNT PIC 9 VALUE 0.
       PROCEDURE DIVISION.
           ADD 1 TO CNT
           DISPLAY "COUNT " CNT
           EXIT PROGRAM.
       END PROGRAM SUBP.
       END PROGRAM MAINP.
