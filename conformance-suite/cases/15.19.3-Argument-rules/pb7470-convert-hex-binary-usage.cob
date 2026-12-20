*>--- conformance-case
*> id: pb7470-convert-hex-binary-usage
*> rules: [AR-15.19.3-4]
*> source-format: free
*> portable: unverified
*>---
      *> kb/Work PB7470 - ISO §2023:15.19.3 AR4: "When the source-format is HEX, argument-1 shall be a valid
      *> string of hexadecimal digits of display or national usage representing complete bytes." B is USAGE
      *> BINARY, so CONVERT(B HEX ANUM) is refused, and the message names the usage in COBOL words, BINARY.
      *> It printed the compiler's own name for a usage (Binary, Packed, Comp5).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7470CVB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B    PIC 9(4) BINARY VALUE 12.
       01 T    PIC X(8).
       PROCEDURE DIVISION.
           MOVE FUNCTION CONVERT(B HEX ANUM) TO T.
           STOP RUN.
