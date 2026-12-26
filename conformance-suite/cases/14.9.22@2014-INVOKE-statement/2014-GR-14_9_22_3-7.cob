      *>--- conformance-case
      *> id: 2014-GR-14_9_22_3-7
      *> rules: [2014-GR-14.9.22.3-7, GR-14.9.23.4-7, SR-14.9.23.3-12,
      *>    2002-GR-14.8.22.3-7]
      *> accept: {from: 2002}
      *> requires: [A.3-46, A.4.12]
      *> source-format: fixed
      *>---
      *> §2014:14.9.22.3 GR7 (INVOKE statement). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r18 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-BOUND-SUBSCRIPT CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INVARGX.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CAX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE CAX.
       01 TT.
          05 T PIC X(2) OCCURS 3 VALUE "AB".
       01 I PIC 9(2) VALUE 9.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-BOUND-SUBSCRIPT.
       H-P.
           DISPLAY "HANDLED".
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           INVOKE CAX "NEW" RETURNING O.
           INVOKE O "M" USING T(I).
           DISPLAY "AFTER1".
           INVOKE O "M" USING BY CONTENT T(I).
           DISPLAY "AFTER2".
           INVOKE O "R" RETURNING T(I).
           DISPLAY "AFTER3".
           MOVE 2 TO I.
           INVOKE O "M" USING T(I).
           STOP RUN.
       END PROGRAM INVARGX.
       IDENTIFICATION DIVISION.
       CLASS-ID. CAX INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC X(2).
       PROCEDURE DIVISION USING L.
           DISPLAY "M RAN " L.
       END METHOD M.
       METHOD-ID. R.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LR PIC X(2).
       PROCEDURE DIVISION RETURNING LR.
           DISPLAY "R RAN".
           MOVE "ZZ" TO LR.
       END METHOD R.
       END OBJECT.
       END CLASS CAX.
