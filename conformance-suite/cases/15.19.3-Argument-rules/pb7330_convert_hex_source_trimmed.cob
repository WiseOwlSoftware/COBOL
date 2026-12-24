*>--- conformance-case
*> id: pb7330_convert_hex_source_trimmed
*> rules: [AR-15.19.3-4]
*> accept: {from: 2023}
*> source-format: free
*>---
      *> PB7330 - ISO §2023:15.19.3 AR4: a HEX source "shall be a valid string of hexadecimal digits ... representing complete
      *> bytes". H (PIC X(4) VALUE "41") holds 41 and two spaces; FUNCTION TRIM returns the digits alone (§2023:15.96.4), which
      *> represent the one byte X"41", and §2023:15.19.4 converts it to the alphanumeric character A. An exactly filled item
      *> (4142) is the bytes X"41" X"42", AB. A compiler that refuses a valid digit string, or mis-pairs the digits, fails a leg.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7330OK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 H     PIC X(4) VALUE "41".
       01 F     PIC X(4) VALUE "4142".
       01 R     PIC X(8).
       PROCEDURE DIVISION.
           MOVE FUNCTION CONVERT(FUNCTION TRIM(H) HEX ANUM) TO R
           IF R = X"41"
               DISPLAY "TRIM OK"
           ELSE
               DISPLAY "TRIM WRONG"
           END-IF
           MOVE FUNCTION CONVERT(F HEX ANUM) TO R
           IF R = X"4142"
               DISPLAY "FULL OK"
           ELSE
               DISPLAY "FULL WRONG"
           END-IF
           STOP RUN.
