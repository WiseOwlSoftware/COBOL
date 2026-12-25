      *>--- conformance-case
      *> id: 2014-GR-8_4_2_2_3-5-2
      *> rules: [2014-GR-8.4.2.2.3-5, GR-8.4.3.2.4-5]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2014:8.4.2.2.3 GR5 (§2023:8.4.3.2.4 GR5): where
      *> function-prototype-name-1 "or function-pointer-name-1 is
      *> specified, the manner used for passing each argument is
      *> determined as follows": an identifier that may receive is
      *> passed BY REFERENCE, an arithmetic expression BY CONTENT.
      *> The function is activated through a function-pointer. It adds
      *> 1 to the external item WX and returns its formal parameter.
      *> For the argument WX the formal parameter is WX itself, so the
      *> result is 42; for WX + 0 it holds the value of the time of
      *> activation, 41.
      *> Fails if an activation through a pointer passes every argument
      *> by content (REF= 41) or by reference.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. FNSEEX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WX PIC 9(4) EXTERNAL.
       LINKAGE SECTION.
       01 L-X PIC 9(4).
       01 L-R PIC 9(4).
       PROCEDURE DIVISION USING L-X RETURNING L-R.
           ADD 1 TO WX
           MOVE L-X TO L-R
           GOBACK.
       END FUNCTION FNSEEX.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PTRMAN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION FNSEEX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FP USAGE FUNCTION-POINTER TO FNSEEX.
       01 WX PIC 9(4) EXTERNAL.
       01 R PIC 9(4).
       01 R-E PIC ZZZ9.
       PROCEDURE DIVISION.
           SET FP TO ADDRESS OF FUNCTION FNSEEX
           MOVE 41 TO WX
           MOVE FUNCTION FP (WX) TO R
           MOVE R TO R-E
           DISPLAY "REF=" R-E
           MOVE 41 TO WX
           MOVE FUNCTION FP (WX + 0) TO R
           MOVE R TO R-E
           DISPLAY "CONTENT=" R-E
           STOP RUN.
       END PROGRAM PTRMAN.
