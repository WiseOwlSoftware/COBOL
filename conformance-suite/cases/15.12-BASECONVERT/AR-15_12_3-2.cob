      *>--- conformance-case
      *> id: AR-15_12_3-2
      *> rules: [AR-15.12.3-2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:15.12.3 AR2 (BASECONVERT function). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> Below base 11 argument-1 shall be an unsigned integer item or
      *> literal (§2023:15.12.3 AR1): 17 meets every reading of it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BCONV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N1 PIC 9(5).
       01 N2 PIC 9(5).
       01 N3 PIC 9(5).
       01 N4 PIC 9(5).
       01  N1-E PIC ZZZZ9.
       01  N2-E PIC ZZZZ9.
       01  N3-E PIC ZZZZ9.
       01  N4-E PIC ZZZZ9.
       PROCEDURE DIVISION.
           COMPUTE N1 = FUNCTION NUMVAL(
               FUNCTION BASECONVERT("FF" 16 10))
           COMPUTE N2 = FUNCTION NUMVAL(
               FUNCTION BASECONVERT("1A" 16 2))
           COMPUTE N3 = FUNCTION NUMVAL(
               FUNCTION BASECONVERT(17 8 10))
           COMPUTE N4 = FUNCTION NUMVAL(
               FUNCTION BASECONVERT("C" 16 8))
           MOVE N1 TO N1-E
           DISPLAY N1-E
           MOVE N2 TO N2-E
           DISPLAY N2-E
           MOVE N3 TO N3-E
           DISPLAY N3-E
           MOVE N4 TO N4-E
           DISPLAY N4-E
           STOP RUN.
