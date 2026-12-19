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
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: GR11: if a program-pointer has been set to point
      *> to the program to be canceled, the result of referencing the
      *> program-pointer in a subsequent CALL statement is undefined;
      *> what the text leaves to the implementor, which this test does
      *> not show: GR11 'the result ... is undefined' leaves open what a
      *> CALL through a pre-CANCEL pointer does. The test also uses SET
      *> PP TO ENTRY (ENTRY is not a 2002 word; use ADDRESS OF PROGRAM)
      *> and DISPLAYs unedited CNT (undefined: §2002:B.2 item 4); by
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
       END PROGRAM MAINP.
