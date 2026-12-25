      *>--- conformance-case
      *> id: 2014-DOC-A_4_10-25
      *> rules: [2014-DOC-A.4.10-25]
      *> accept: [2014]
      *> requires: [A.3-46, A.4.11, A.4.12]
      *> source-format: fixed
      *>---
      *> §2014:A.4.10 item 25: the exception conditions EC-REPORT and
      *> EC-FLOW-REPORT "in the RAISING phrase of the EXIT and GOBACK
      *> statements, the RAISING phrase of the procedure division
      *> header, the USE statement, the RAISE statement, and the TURN
      *> compiler directive". Each of the places is written: the
      *> directive, the USE statement, RAISE, GOBACK, EXIT PROGRAM,
      *> EXIT FUNCTION and EXIT METHOD; the declarative shows the
      *> condition that each statement sets to exist in the program
      *> that activates it. The header is not written: "Exception-
      *> name-1 shall be a level-3 exception-name for EC-USER"
      *> (§2014:14.2.2 SR7), so no header names these conditions.
       >>TURN EC-REPORT EC-FLOW-REPORT CHECKING ON
       IDENTIFICATION DIVISION.
       FUNCTION-ID. FNX.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC 9.
       PROCEDURE DIVISION RETURNING R.
       P.
           MOVE 7 TO R
           EXIT FUNCTION RAISING EXCEPTION EC-REPORT-PAGE-WIDTH.
       END FUNCTION FNX.
       IDENTIFICATION DIVISION.
       CLASS-ID. K25 INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. MX.
       PROCEDURE DIVISION.
           EXIT METHOD RAISING EXCEPTION EC-REPORT-LINE-OVERLAP.
       END METHOD MX.
       END OBJECT.
       END CLASS K25.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EC25ALL.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION FNX
           CLASS K25.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 0.
       01 O USAGE OBJECT REFERENCE K25.
       PROCEDURE DIVISION.
       DECLARATIVES.
       S1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-REPORT EC-FLOW-REPORT.
       P1.
           DISPLAY "DECL " FUNCTION TRIM(FUNCTION EXCEPTION-STATUS)
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           DISPLAY "1 RAISE"
           RAISE EXCEPTION EC-REPORT-INACTIVE
           DISPLAY "2 RAISE"
           RAISE EXCEPTION EC-FLOW-REPORT
           DISPLAY "3 GOBACK"
           CALL "SUBG"
           DISPLAY "4 GOBACK"
           CALL "SUBH"
           DISPLAY "5 EXIT PROGRAM"
           CALL "SUBX"
           DISPLAY "6 EXIT PROGRAM"
           CALL "SUBY"
           DISPLAY "7 EXIT FUNCTION"
           MOVE FUNCTION FNX TO N
           DISPLAY "8 EXIT METHOD"
           INVOKE K25 "NEW" RETURNING O
           INVOKE O "MX"
           DISPLAY "9 END"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBG.
       PROCEDURE DIVISION.
       P.
           GOBACK RAISING EXCEPTION EC-REPORT-ACTIVE.
       END PROGRAM SUBG.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBH.
       PROCEDURE DIVISION.
       P.
           GOBACK RAISING EXCEPTION EC-FLOW-REPORT.
       END PROGRAM SUBH.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBX.
       PROCEDURE DIVISION.
       P.
           EXIT PROGRAM RAISING EXCEPTION EC-FLOW-REPORT.
       END PROGRAM SUBX.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBY.
       PROCEDURE DIVISION.
       P.
           EXIT PROGRAM RAISING EXCEPTION EC-REPORT-SUM-SIZE.
       END PROGRAM SUBY.
       END PROGRAM EC25ALL.
