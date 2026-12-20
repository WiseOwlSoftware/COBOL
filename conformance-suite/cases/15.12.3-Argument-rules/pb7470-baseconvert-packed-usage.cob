*>--- conformance-case
*> id: pb7470-baseconvert-packed-usage
*> rules: [AR-15.12.3-1]
*> source-format: free
*> portable: unverified
*>---
      *> kb/Work PB7470 - ISO §2023:15.12.3 AR1: "Argument-1 is the input data item to be converted and shall be
      *> a usage display or national data item or literal". P is USAGE PACKED-DECIMAL, so BASECONVERT(P 10 16)
      *> is refused, and the message names the usage in COBOL words, PACKED-DECIMAL, not the compiler's own
      *> name for it (Packed).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7470BCP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P    PIC 9(4) PACKED-DECIMAL VALUE 12.
       01 T    PIC X(8).
       PROCEDURE DIVISION.
           MOVE FUNCTION BASECONVERT(P 10 16) TO T.
           STOP RUN.
