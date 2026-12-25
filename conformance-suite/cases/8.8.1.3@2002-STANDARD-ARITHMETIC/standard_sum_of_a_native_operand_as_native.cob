      *>--- conformance-case
      *> id: standard_sum_of_a_native_operand_as_native
      *> rules: [2002-GR-8.8.1.3-p1, 2014-GR-8.8.1.3-p1]
      *> accept: [2002, 2014]
      *> requires: [A.3-22, A.4.11, arithmetic-standard-2002]
      *> source-format: fixed
      *>---
      *> §2002:8.8.1.3, §2014:8.8.1.3: when a data item of usage
      *> "float-short, float-long, or float-extended is an operand in
      *> an arithmetic expression, an arithmetic statement, the SUM
      *> clause, or certain integer and numeric functions, the
      *> techniques used shall be those specified for native
      *> arithmetic."
      *> SUMNAT and SUMSTD are the same program but for the ARITHMETIC
      *> clause, NATIVE in one and STANDARD in the other. Each adds a
      *> FLOAT-LONG item of value 0.1 three times to a sum counter.
      *> What native arithmetic gives is the implementor's choice, so
      *> the sum is not printed; that both programs use it is not his,
      *> so the two sums are compared: SAME. Each lies near 0.3, which
      *> shows that the items were added.
      *> Fails if the STANDARD program accumulates the counter by
      *> standard arithmetic, whose 32 digits are not those of the
      *> implementor's native method.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUMCMP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  RN PIC 9V9(30) VALUE 0.
       01  RS PIC 9V9(30) VALUE 9.
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "SUMNAT" USING RN
           CALL "SUMSTD" USING RS
           IF RN > 0.29 AND RN < 0.31 DISPLAY "ADDED"
           ELSE DISPLAY "NOT ADDED" END-IF
           IF RN = RS DISPLAY "SAME"
           ELSE DISPLAY "DIFFERENT" END-IF
           STOP RUN.
       END PROGRAM SUMCMP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUMNAT.
       OPTIONS.
           ARITHMETIC IS NATIVE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "SUMNAT.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R-1.
       WORKING-STORAGE SECTION.
       01  FL USAGE FLOAT-LONG VALUE 0.1.
       LINKAGE SECTION.
       01  RES PIC 9V9(30).
       REPORT SECTION.
       RD  R-1 CONTROL IS FINAL.
       01  DE-1 TYPE DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC X VALUE "D".
       01  CF-1 TYPE CONTROL FOOTING FINAL LINE PLUS 1.
           05  CTR COLUMN 1 PIC 9V9(30) SUM FL.
       PROCEDURE DIVISION USING RES.
       SUM-P.
           OPEN OUTPUT PRT
           INITIATE R-1
           PERFORM 3 TIMES
               GENERATE DE-1
           END-PERFORM
           MOVE CTR TO RES
           TERMINATE R-1
           CLOSE PRT
           GOBACK.
       END PROGRAM SUMNAT.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUMSTD.
       OPTIONS.
           ARITHMETIC IS STANDARD.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "SUMSTD.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R-1.
       WORKING-STORAGE SECTION.
       01  FL USAGE FLOAT-LONG VALUE 0.1.
       LINKAGE SECTION.
       01  RES PIC 9V9(30).
       REPORT SECTION.
       RD  R-1 CONTROL IS FINAL.
       01  DE-1 TYPE DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC X VALUE "D".
       01  CF-1 TYPE CONTROL FOOTING FINAL LINE PLUS 1.
           05  CTR COLUMN 1 PIC 9V9(30) SUM FL.
       PROCEDURE DIVISION USING RES.
       SUM-P.
           OPEN OUTPUT PRT
           INITIATE R-1
           PERFORM 3 TIMES
               GENERATE DE-1
           END-PERFORM
           MOVE CTR TO RES
           TERMINATE R-1
           CLOSE PRT
           GOBACK.
       END PROGRAM SUMSTD.
