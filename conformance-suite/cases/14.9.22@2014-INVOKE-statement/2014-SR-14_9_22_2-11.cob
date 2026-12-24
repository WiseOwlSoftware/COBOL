      *>--- conformance-case
      *> id: 2014-SR-14_9_22_2-11
      *> rules: [2014-SR-14.9.22.2-11]
      *> accept: [2014]
      *> requires: [2014-A.3-9]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.22.2 SR11 (INVOKE statement). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r18 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> §2014:14.9.22.2 SR11: identifier-4 in the file section.
       IDENTIFICATION DIVISION.
       CLASS-ID. PK INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           CLASS PK.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OD PIC X(4) VALUE "odat".
       01 OPR PIC X(4) VALUE "prop" PROPERTY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. TB.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC 1(8) USAGE BIT.
       PROCEDURE DIVISION USING L.
           DISPLAY "TB " L
           MOVE B"00000000" TO L
           GOBACK.
       END METHOD TB.
       IDENTIFICATION DIVISION.
       METHOD-ID. TBA.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC 1 ANY LENGTH USAGE BIT.
       PROCEDURE DIVISION USING L.
           DISPLAY "TBA"
           GOBACK.
       END METHOD TBA.
       IDENTIFICATION DIVISION.
       METHOD-ID. TBG.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L GROUP-USAGE BIT.
          05 L1 PIC 1(8).
       PROCEDURE DIVISION USING L.
           DISPLAY "TBG"
           GOBACK.
       END METHOD TBG.
       IDENTIFICATION DIVISION.
       METHOD-ID. TXG.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L.
          05 L1 PIC X.
       PROCEDURE DIVISION USING L.
           DISPLAY "TXG"
           GOBACK.
       END METHOD TXG.
       IDENTIFICATION DIVISION.
       METHOD-ID. TX.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC X(4).
       PROCEDURE DIVISION USING L.
           DISPLAY "TX " L
           MOVE "wxyz" TO L
           GOBACK.
       END METHOD TX.
       IDENTIFICATION DIVISION.
       METHOD-ID. TN.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC N(4).
       PROCEDURE DIVISION USING L.
           DISPLAY "TN " L
           GOBACK.
       END METHOD TN.
       IDENTIFICATION DIVISION.
       METHOD-ID. TP.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L USAGE POINTER.
       PROCEDURE DIVISION USING L.
           DISPLAY "TP"
           GOBACK.
       END METHOD TP.
       IDENTIFICATION DIVISION.
       METHOD-ID. TV.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC S9(4) BINARY.
       PROCEDURE DIVISION USING BY VALUE L.
           DISPLAY "TV"
           GOBACK.
       END METHOD TV.
       IDENTIFICATION DIVISION.
       METHOD-ID. GB.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC 1(8) USAGE BIT.
       PROCEDURE DIVISION RETURNING L.
           MOVE B"10101010" TO L
           GOBACK.
       END METHOD GB.
       IDENTIFICATION DIVISION.
       METHOD-ID. GX.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC X(4).
       PROCEDURE DIVISION RETURNING L.
           MOVE "ret4" TO L
           GOBACK.
       END METHOD GX.
       IDENTIFICATION DIVISION.
       METHOD-ID. GOB.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L USAGE OBJECT REFERENCE PK.
       PROCEDURE DIVISION RETURNING L.
           SET L TO SELF
           GOBACK.
       END METHOD GOB.
       IDENTIFICATION DIVISION.
       METHOD-ID. RUNIT.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 AR USAGE OBJECT REFERENCE ACTIVE-CLASS.
       01 MA PIC X(2) VALUE "TX".
       01 LS PIC X(4) VALUE "locl".
       01 PT USAGE POINTER.
       PROCEDURE DIVISION.
           CONTINUE
           GOBACK.
       END METHOD RUNIT.
       END OBJECT.
       END CLASS PK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PK
           PROPERTY OPR.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "s11.dat".
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 FR PIC X(4).
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE PK.
       01 U USAGE OBJECT REFERENCE.
       01 I PIC 9 VALUE 1.
       01 X PIC X(4) VALUE "ABCD".
       
       PROCEDURE DIVISION.
       MAIN-PARA.
           INVOKE PK "NEW" RETURNING O
           SET U TO O
           OPEN OUTPUT F
           INVOKE O "GX" RETURNING FR
           DISPLAY FR
           CLOSE F
           DISPLAY "END"
           STOP RUN.
       END PROGRAM PPROG.
