      *>--- conformance-case
      *> id: pb8242_format_restores_set_content
      *> rules: [GR-13.18.24.4-11, 2014-GR-13.18.24.3-11]
      *> accept: {from: 2014}
      *> constructs: [format-clause-2002]
      *> requires: [A.3-17, A.3-18, A.3-23, A.4.8]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB8242. The infinities and the NaNs that SET
      *> CONTENT stores in items of the standard floating-point
      *> usages, in either byte order, are the same after a WRITE
      *> and a READ with a FORMAT clause (§2023:13.18.24.4 GR11,
      *> §2014:13.18.24.3 GR11): the class condition tells an
      *> infinity, a quiet NaN and a signaling NaN apart, and the
      *> sign condition is true of the sign of either. An ordinary
      *> record after them is written and restored.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P8242B.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "p8242b.dat"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD F RECORD IS VARYING IN SIZE FROM 1 TO 200 CHARACTERS
           FORMAT NUMERIC DATA.
       01 F-REC.
          05 F-64 USAGE FLOAT-BINARY-64 HIGH-ORDER-LEFT.
          05 F-64R USAGE FLOAT-BINARY-64 HIGH-ORDER-RIGHT.
          05 F-32 USAGE FLOAT-BINARY-32 HIGH-ORDER-LEFT.
          05 F-32R USAGE FLOAT-BINARY-32 HIGH-ORDER-RIGHT.
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F.
           SET CONTENT OF F-64
               TO FLOAT-INFINITY.
           SET CONTENT OF F-64R
               TO FLOAT-INFINITY.
           SET CONTENT OF F-32
               TO FLOAT-INFINITY.
           SET CONTENT OF F-32R
               TO FLOAT-INFINITY.
           WRITE F-REC.
           DISPLAY "WRITE " FS.
           SET CONTENT OF F-64
               TO FLOAT-INFINITY SIGN NEGATIVE.
           SET CONTENT OF F-64R
               TO FLOAT-INFINITY SIGN NEGATIVE.
           SET CONTENT OF F-32
               TO FLOAT-INFINITY SIGN NEGATIVE.
           SET CONTENT OF F-32R
               TO FLOAT-INFINITY SIGN NEGATIVE.
           WRITE F-REC.
           DISPLAY "WRITE " FS.
           SET CONTENT OF F-64
               TO FLOAT-NOT-A-NUMBER SIGN NEGATIVE.
           SET CONTENT OF F-64R
               TO FLOAT-NOT-A-NUMBER SIGN NEGATIVE.
           SET CONTENT OF F-32
               TO FLOAT-NOT-A-NUMBER SIGN NEGATIVE.
           SET CONTENT OF F-32R
               TO FLOAT-NOT-A-NUMBER SIGN NEGATIVE.
           WRITE F-REC.
           DISPLAY "WRITE " FS.
           SET CONTENT OF F-64
               TO FLOAT-NOT-A-NUMBER-SIGNALING.
           SET CONTENT OF F-64R
               TO FLOAT-NOT-A-NUMBER-SIGNALING.
           SET CONTENT OF F-32
               TO FLOAT-NOT-A-NUMBER-SIGNALING.
           SET CONTENT OF F-32R
               TO FLOAT-NOT-A-NUMBER-SIGNALING.
           WRITE F-REC.
           DISPLAY "WRITE " FS.
           MOVE 1.5 TO F-64 F-64R F-32 F-32R.
           WRITE F-REC.
           DISPLAY "WRITE " FS.
           CLOSE F.
           OPEN INPUT F.
           MOVE 1 TO F-64 F-64R F-32 F-32R.
           READ F AT END DISPLAY "END" END-READ.
           IF F-64 IS FLOAT-INFINITY
               AND F-64 IS POSITIVE
               DISPLAY "PLUS INFINITY F-64" END-IF.
           IF F-64R IS FLOAT-INFINITY
               AND F-64R IS POSITIVE
               DISPLAY "PLUS INFINITY F-64R" END-IF.
           IF F-32 IS FLOAT-INFINITY
               AND F-32 IS POSITIVE
               DISPLAY "PLUS INFINITY F-32" END-IF.
           IF F-32R IS FLOAT-INFINITY
               AND F-32R IS POSITIVE
               DISPLAY "PLUS INFINITY F-32R" END-IF.
           MOVE 1 TO F-64 F-64R F-32 F-32R.
           READ F AT END DISPLAY "END" END-READ.
           IF F-64 IS FLOAT-INFINITY
               AND F-64 IS NEGATIVE
               DISPLAY "MINUS INFINITY F-64" END-IF.
           IF F-64R IS FLOAT-INFINITY
               AND F-64R IS NEGATIVE
               DISPLAY "MINUS INFINITY F-64R" END-IF.
           IF F-32 IS FLOAT-INFINITY
               AND F-32 IS NEGATIVE
               DISPLAY "MINUS INFINITY F-32" END-IF.
           IF F-32R IS FLOAT-INFINITY
               AND F-32R IS NEGATIVE
               DISPLAY "MINUS INFINITY F-32R" END-IF.
           MOVE 1 TO F-64 F-64R F-32 F-32R.
           READ F AT END DISPLAY "END" END-READ.
           IF F-64 IS FLOAT-NOT-A-NUMBER-QUIET
               AND F-64 IS NEGATIVE
               DISPLAY "QUIET NAN F-64" END-IF.
           IF F-64R IS FLOAT-NOT-A-NUMBER-QUIET
               AND F-64R IS NEGATIVE
               DISPLAY "QUIET NAN F-64R" END-IF.
           IF F-32 IS FLOAT-NOT-A-NUMBER-QUIET
               AND F-32 IS NEGATIVE
               DISPLAY "QUIET NAN F-32" END-IF.
           IF F-32R IS FLOAT-NOT-A-NUMBER-QUIET
               AND F-32R IS NEGATIVE
               DISPLAY "QUIET NAN F-32R" END-IF.
           MOVE 1 TO F-64 F-64R F-32 F-32R.
           READ F AT END DISPLAY "END" END-READ.
           IF F-64 IS FLOAT-NOT-A-NUMBER-SIGNALING
               AND F-64 IS POSITIVE
               DISPLAY "SIGNALING NAN F-64" END-IF.
           IF F-64R IS FLOAT-NOT-A-NUMBER-SIGNALING
               AND F-64R IS POSITIVE
               DISPLAY "SIGNALING NAN F-64R" END-IF.
           IF F-32 IS FLOAT-NOT-A-NUMBER-SIGNALING
               AND F-32 IS POSITIVE
               DISPLAY "SIGNALING NAN F-32" END-IF.
           IF F-32R IS FLOAT-NOT-A-NUMBER-SIGNALING
               AND F-32R IS POSITIVE
               DISPLAY "SIGNALING NAN F-32R" END-IF.
           READ F AT END DISPLAY "END" END-READ.
           IF F-64 = 1.5 AND F-64R = 1.5 AND F-32 = 1.5 AND F-32R = 1.5
               DISPLAY "ORDINARY" END-IF.
           CLOSE F.
           STOP RUN.
