      *>--- conformance-case
      *> id: 2014-FMT-8_4_2_4_1
      *> rules: [2014-FMT-8.4.2.4.1]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:8.4.2.4.1 (Inline method invocation). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r37 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INLARG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS INLC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A1 USAGE OBJECT REFERENCE INLC.
       01 B1 PIC 1(4) VALUE B"1010".
       01 W  PIC X(4).
       PROCEDURE DIVISION.
       MAIN.
           INVOKE INLC "NEW" RETURNING A1.
           MOVE A1 :: "BITS" (B1 B-OR B"0001") TO W.
           DISPLAY "1=" W.
           MOVE A1 :: "TXT" ("AB") TO W.
           DISPLAY "2=" W.
           STOP RUN.
       END PROGRAM INLARG.
       IDENTIFICATION DIVISION.
       CLASS-ID. INLC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. BITS.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-B PIC 1(4).
       01 LK-R PIC X(4).
       PROCEDURE DIVISION USING LK-B RETURNING LK-R.
       MAIN.
           MOVE LK-B TO LK-R.
       END METHOD BITS.
       METHOD-ID. TXT.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-T PIC X(4).
       01 LK-R PIC X(4).
       PROCEDURE DIVISION USING LK-T RETURNING LK-R.
       MAIN.
           MOVE LK-T TO LK-R.
       END METHOD TXT.
       END OBJECT.
       END CLASS INLC.
