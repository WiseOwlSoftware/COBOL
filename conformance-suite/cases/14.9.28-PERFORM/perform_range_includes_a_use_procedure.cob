      *>--- conformance-case
      *> id: perform_range_includes_a_use_procedure
      *> rules: [2002-GR-14.8.27.3-10, 2014-GR-14.9.27.3-10,
      *>    GR-14.9.28.4-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:14.9.28.4 GR1 (§2014:14.9.27.3 GR10, §2002:14.8.27.3
      *> GR10): "Declarative procedures that are executed as a result
      *> of the execution of statements in the range of a PERFORM
      *> statement are included in the range of the PERFORM
      *> statement. The statements in the range of a PERFORM
      *> statement need not appear consecutively".
      *> The second READ in the range of PERFORM READ-P finds the end
      *> of the file; its USE procedure, which performs a paragraph
      *> itself, runs, and the control returns to the statement after
      *> the READ, and from the end of READ-P to the statement after
      *> the PERFORM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PRFRNGU.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "prfrngu.dat" FILE STATUS IS ST.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 F-R PIC X(3).
       WORKING-STORAGE SECTION.
       01 ST PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-1 SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON F.
       D-1-P.
           PERFORM D-1-SHOW.
           DISPLAY "USE ENDS".
           GO TO D-1-END.
       D-1-SHOW.
           DISPLAY "USE " ST.
       D-1-END.
           EXIT.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           OPEN OUTPUT F
           MOVE "ONE" TO F-R
           WRITE F-R
           CLOSE F
           OPEN INPUT F
           PERFORM READ-P
           DISPLAY "AFTER THE PERFORM"
           CLOSE F
           STOP RUN.
       READ-P.
           READ F
           DISPLAY "RECORD " F-R
           READ F
           DISPLAY "AFTER THE READ".
       NEXT-P.
           DISPLAY "NEXT PARAGRAPH: WRONG".
