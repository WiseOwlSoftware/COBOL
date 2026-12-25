      *>--- conformance-case
      *> id: GR-13_18_60_4-21
      *> rules: [GR-13.18.60.4-21, 2014-FMT-13.18.60.1,
      *>    2014-GR-13.18.60.3-20, DOC-A.3-16, FMT-13.18.60.2]
      *> accept: {from: 2014}
      *> requires: [A.3-16]
      *> source-format: fixed
      *>---
      *> §2023:13.18.60.4 GR21 (USAGE clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SGNLEN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S1 USAGE BINARY-CHAR SIGNED.
       01 U1 USAGE BINARY-CHAR UNSIGNED.
       01 S2 USAGE BINARY-SHORT SIGNED.
       01 U2 USAGE BINARY-SHORT UNSIGNED.
       01 S3 USAGE BINARY-LONG SIGNED.
       01 U3 USAGE BINARY-LONG UNSIGNED.
       01 S4 USAGE BINARY-DOUBLE SIGNED.
       01 U4 USAGE BINARY-DOUBLE UNSIGNED.
       PROCEDURE DIVISION.
           IF FUNCTION BYTE-LENGTH(S1) = FUNCTION BYTE-LENGTH(U1)
              DISPLAY "CHAR SAME"
           ELSE
              DISPLAY "CHAR DIFF"
           END-IF
           IF FUNCTION BYTE-LENGTH(S2) = FUNCTION BYTE-LENGTH(U2)
              DISPLAY "SHORT SAME"
           ELSE
              DISPLAY "SHORT DIFF"
           END-IF
           IF FUNCTION BYTE-LENGTH(S3) = FUNCTION BYTE-LENGTH(U3)
              DISPLAY "LONG SAME"
           ELSE
              DISPLAY "LONG DIFF"
           END-IF
           IF FUNCTION BYTE-LENGTH(S4) = FUNCTION BYTE-LENGTH(U4)
              DISPLAY "DOUBLE SAME"
           ELSE
              DISPLAY "DOUBLE DIFF"
           END-IF
           STOP RUN.
