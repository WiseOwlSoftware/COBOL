      *>--- conformance-case
      *> id: 2002-GR-13_16_58_3-13
      *> rules: [2002-GR-13.16.58.3-13, 2014-GR-13.18.60.3-20,
      *>    GR-13.18.60.4-21]
      *> accept: {from: 2002}
      *> requires: [A.3-16]
      *> source-format: fixed
      *>---
      *> §2002:13.16.58.3 GR13 (USAGE clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> "The length and alignment of a data item described with the
      *> SIGNED phrase shall be the same as the length and alignment of
      *> a data item described with the UNSIGNED phrase"
      *> (§2023:13.18.60.4 GR21 likewise). Each group of the second
      *> part has a synchronized item after one character: the
      *> alignment decides the slack bytes before it, so groups of
      *> another alignment have another length or another place of the
      *> item, which is of one length.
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
       01 S-CH.
          05 PIC X.
          05 USAGE BINARY-CHAR SIGNED SYNCHRONIZED.
          05 PIC X.
       01 U-CH.
          05 PIC X.
          05 USAGE BINARY-CHAR UNSIGNED SYNCHRONIZED.
          05 PIC X.
       01 S-SH.
          05 PIC X.
          05 USAGE BINARY-SHORT SIGNED SYNCHRONIZED.
          05 PIC X.
       01 U-SH.
          05 PIC X.
          05 USAGE BINARY-SHORT UNSIGNED SYNCHRONIZED.
          05 PIC X.
       01 S-LO.
          05 PIC X.
          05 USAGE BINARY-LONG SIGNED SYNCHRONIZED.
          05 PIC X.
       01 U-LO.
          05 PIC X.
          05 USAGE BINARY-LONG UNSIGNED SYNCHRONIZED.
          05 PIC X.
       01 S-DO.
          05 PIC X.
          05 USAGE BINARY-DOUBLE SIGNED SYNCHRONIZED.
          05 PIC X.
       01 U-DO.
          05 PIC X.
          05 USAGE BINARY-DOUBLE UNSIGNED SYNCHRONIZED.
          05 PIC X.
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
           IF FUNCTION BYTE-LENGTH(S-CH) =
              FUNCTION BYTE-LENGTH(U-CH)
               DISPLAY "CHAR ALIGNED THE SAME"
           ELSE
               DISPLAY "CHAR ALIGNED ANOTHER WAY"
           END-IF
           IF FUNCTION BYTE-LENGTH(S-SH) =
              FUNCTION BYTE-LENGTH(U-SH)
               DISPLAY "SHORT ALIGNED THE SAME"
           ELSE
               DISPLAY "SHORT ALIGNED ANOTHER WAY"
           END-IF
           IF FUNCTION BYTE-LENGTH(S-LO) =
              FUNCTION BYTE-LENGTH(U-LO)
               DISPLAY "LONG ALIGNED THE SAME"
           ELSE
               DISPLAY "LONG ALIGNED ANOTHER WAY"
           END-IF
           IF FUNCTION BYTE-LENGTH(S-DO) =
              FUNCTION BYTE-LENGTH(U-DO)
               DISPLAY "DOUBLE ALIGNED THE SAME"
           ELSE
               DISPLAY "DOUBLE ALIGNED ANOTHER WAY"
           END-IF
           STOP RUN.
