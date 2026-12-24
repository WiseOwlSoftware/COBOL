      *>--- conformance-case
      *> id: 2014-GR-14_9_22_3-7-2
      *> rules: [2014-GR-14.9.22.3-7]
      *> accept: [2014]
      *> requires: [2014-A.4.11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.22.3 GR7 (INVOKE statement). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r18 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> portable: unverified
       >>TURN EC-BOUND-SUBSCRIPT CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INVEXPX.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CEX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 U USAGE OBJECT REFERENCE.
       01 O USAGE OBJECT REFERENCE CEX.
       01 TT.
          05 T PIC 9(2) OCCURS 3 VALUE 4.
       01 BB.
          05 B PIC 1(4) OCCURS 3 VALUE B"1100".
       01 NN.
          05 N PIC X(2) OCCURS 3 VALUE "M".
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
           INVOKE CEX "NEW" RETURNING O.
           SET U TO O.
           INVOKE O "M" USING BY CONTENT T(I) + 1.
           DISPLAY "AFTER1".
           INVOKE O "V" USING BY VALUE T(I) + 1.
           DISPLAY "AFTER2".
           INVOKE O "Q" USING BY CONTENT B(I) B-AND B(1).
           DISPLAY "AFTER3".
           INVOKE U N(I) USING T(1).
           DISPLAY "AFTER4".
           STOP RUN.
       END PROGRAM INVEXPX.
       IDENTIFICATION DIVISION.
       CLASS-ID. CEX INHERITS FROM BASE.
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
       01 L PIC 9(2).
       PROCEDURE DIVISION USING L.
           DISPLAY "M RAN".
       END METHOD M.
       METHOD-ID. V.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC 9(2).
       PROCEDURE DIVISION USING BY VALUE L.
           DISPLAY "V RAN".
       END METHOD V.
       METHOD-ID. Q.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC 1(4).
       PROCEDURE DIVISION USING L.
           DISPLAY "Q RAN".
       END METHOD Q.
       END OBJECT.
       END CLASS CEX.
