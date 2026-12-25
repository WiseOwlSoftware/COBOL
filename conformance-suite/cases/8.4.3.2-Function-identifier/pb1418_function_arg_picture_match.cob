*>--- conformance-case
*> id: pb1418_function_arg_picture_match
*> rules: [SR-8.4.3.2.3-13, SR-13.7.3-3, 2014-SR-8.4.2.2.2-13,
*>    2014-SR-13.7.2-3, 2014-GR-14.8-p1, 2002-GR-14.7-p1, 2014-SR-14.8.1.2.1-L2.2]
*> accept: {from: 2002}
*> source-format: free
*>---
*> Control of pb1418-function-arg-picture-mismatch. §2023:8.4.3.2.3 SR13 (§2014:8.4.2.2.2 SR13): the argument WN has the PICTURE
*> of the formal parameter, so the two conform (§2023:14.8.2.3.2), and the function returns its 13.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. N1418PG.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-X PIC 9(4).
       01 L-R PIC 9(4).
       PROCEDURE DIVISION USING L-X RETURNING L-R.
           MOVE L-X TO L-R
           GOBACK.
       END FUNCTION N1418PG.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. N1418PN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION N1418PG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WX PIC X(4) VALUE "0013".
       01 WN PIC 9(4) VALUE 13.
       01 WR PIC 9(4).
       01 WE PIC ZZZ9.
       PROCEDURE DIVISION.
           COMPUTE WR = FUNCTION N1418PG(WN)
           MOVE WR TO WE
           DISPLAY "X=" WE
           STOP RUN.
       END PROGRAM N1418PN.
