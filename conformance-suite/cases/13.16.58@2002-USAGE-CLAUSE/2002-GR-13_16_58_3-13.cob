      *>--- conformance-case
      *> id: 2002-GR-13_16_58_3-13
      *> rules: [2002-GR-13.16.58.3-13, 2014-GR-13.18.60.3-20]
      *> accept: [2002, 2014]
      *> requires: [2002-B.3-4, 2014-A.3-10]
      *> source-format: fixed
      *>---
      *> §2002:13.16.58.3 GR13 (USAGE clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. USGLEN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S-CHAR   USAGE BINARY-CHAR SIGNED.
       01 U-CHAR   USAGE BINARY-CHAR UNSIGNED.
       01 S-SHORT  USAGE BINARY-SHORT SIGNED.
       01 U-SHORT  USAGE BINARY-SHORT UNSIGNED.
       01 S-LONG   USAGE BINARY-LONG SIGNED.
       01 U-LONG   USAGE BINARY-LONG UNSIGNED.
       01 S-DOUBLE USAGE BINARY-DOUBLE SIGNED.
       01 U-DOUBLE USAGE BINARY-DOUBLE UNSIGNED.
       PROCEDURE DIVISION.
           IF FUNCTION BYTE-LENGTH(S-CHAR) =
              FUNCTION BYTE-LENGTH(U-CHAR)
               DISPLAY "CHAR SAME"
           ELSE
               DISPLAY "CHAR DIFFERENT"
           END-IF
           IF FUNCTION BYTE-LENGTH(S-SHORT) =
              FUNCTION BYTE-LENGTH(U-SHORT)
               DISPLAY "SHORT SAME"
           ELSE
               DISPLAY "SHORT DIFFERENT"
           END-IF
           IF FUNCTION BYTE-LENGTH(S-LONG) =
              FUNCTION BYTE-LENGTH(U-LONG)
               DISPLAY "LONG SAME"
           ELSE
               DISPLAY "LONG DIFFERENT"
           END-IF
           IF FUNCTION BYTE-LENGTH(S-DOUBLE) =
              FUNCTION BYTE-LENGTH(U-DOUBLE)
               DISPLAY "DOUBLE SAME"
           ELSE
               DISPLAY "DOUBLE DIFFERENT"
           END-IF
           STOP RUN.
