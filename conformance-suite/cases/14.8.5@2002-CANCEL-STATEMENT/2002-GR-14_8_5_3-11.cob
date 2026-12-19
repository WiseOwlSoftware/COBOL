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
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> 8.4.2.12.3 GR2: the address is that of the outermost program
      *> named by its PROGRAM-ID; a contained SUBP cannot be located, so
      *> PP is NULL and CALL PP fails; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PP USAGE PROGRAM-POINTER.
       PROCEDURE DIVISION.
           SET PP TO ADDRESS OF PROGRAM "SUBP"
           CALL PP
           CALL PP
           CANCEL "SUBP"
           SET PP TO ADDRESS OF PROGRAM "SUBP"
           CALL PP
           DISPLAY "DONE"
           STOP RUN.
       END PROGRAM MAINP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CNT PIC 9 VALUE 0.
       01 ED PIC Z.
       PROCEDURE DIVISION.
           ADD 1 TO CNT
           MOVE CNT TO ED
           DISPLAY "COUNT " ED
           EXIT PROGRAM.
       END PROGRAM SUBP.
