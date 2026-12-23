      *>--- conformance-case
      *> id: 2014-SR-14_2_2-6
      *> rules: [2014-SR-14.2.2-6]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.2.2 SR6 (Procedure division structure). A refusal: the
      *> rule forbids line 19 of the program below, and WiseOwl refuses
      *> it at 2014 with COBOL2648 there; a compiler that accepts it
      *> fails. Placed from written and run by inventory-2014 r15 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> draft 2014-SR-14.2.2-6: a program RETURNING one of its USING
      *> formals is refused
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S44S6M.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9 VALUE 0.
       01 Y PIC 9 VALUE 0.
       PROCEDURE DIVISION.
           CALL "S44S6" USING X RETURNING Y
           DISPLAY "Y=" Y
           STOP RUN.
       END PROGRAM S44S6M.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S44S6.
       DATA DIVISION.
       LINKAGE SECTION.
       01 A PIC 9.
       PROCEDURE DIVISION USING A RETURNING A.
           MOVE 7 TO A
           GOBACK.
       END PROGRAM S44S6.
