      *>--- conformance-case
      *> id: 2002-GR-14_5_12_2-p1-2
      *> rules: [2002-GR-14.5.12.2-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.5.12.2 p1 (Condition handling). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2002 w2 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-DATA-INCOMPATIBLE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ONLYC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ED PIC ZZ9.
       01 ED-X REDEFINES ED PIC X(3).
       01 X PIC X(3).
       01 AL PIC A(3).
       01 AL-X REDEFINES AL PIC X(3).
       01 Y PIC X(3).
       PROCEDURE DIVISION.
           MOVE "ABC" TO ED-X
           MOVE ED TO X
           DISPLAY X
           MOVE "1$2" TO AL-X
           MOVE AL TO Y
           DISPLAY Y
           IF ED = "ABC" DISPLAY "CMP" END-IF
           DISPLAY "END"
           STOP RUN.
