*>--- conformance-case
*> id: pb8110_returning_slice_checking_off
*> rules: [GR-9.3.6-L3.7]
*> accept: {from: 2002}
*> source-format: free
*> portable: unverified
*>---
      *> kb/Work PB8110 - under --conformance-checking off an elementary returning item reaches a reference-modified
      *> RETURNING item by the MOVE that WiseOwl's determination D-NONCONFORMING-ACTIVATION gives a pair that does not
      *> conform and does match. With checking on E1 to E4 are refused: the slice has another length than the result or
      *> is not numeric (14.8.3.3; 8.4.3.3.4 GR5 and GR6). 9.3.6 match rule 7: the returning item "may be a sending item in a MOVE statement" with the
      *> invocation's as the receiver (cite.py --check "§2023:9.3.6 GRL3.7" -> OK); COBOL-2002 binds by name (§2002:9.3.5).
      *> THE MOVE. The receiver is the slice, so the characters are aligned at its leftmost position and "any excess
      *> characters are truncated" or the slice is space filled (14.6.8.5), and the positions outside it are untouched.
      *> A leg fails if the MOVE is made into the whole item's description (a numeric result into the numeric item PIC 9(8)
      *> would be aligned at its right end), or if a position outside the slice changes.
      *> DERIVATION (Y8 = "ABCDEFGH", N8 = 12345678, YG = "ABCDEFGH" before each leg):
      *>   E1  PIC X(4) "ret4" into Y8(1:2)              -> reCDEFGH
      *>   E2  PIC X(4) into Y8(3:5), one space of fill  -> "ABret4 H"
      *>   E3  PIC 9(4) 0077 into Y8(2:4)                -> A0077FGH
      *>   E4  PIC 9(4) 0077 into N8(1:4), a slice of a numeric item, alphanumeric (GR6 c)) -> 00775678
      *>   E5  PIC X(4) into YG(5:4), a slice of a group -> ABCDret4
      *>   E6  PIC X ANY LENGTH, as long as the slice Y8(1:6) it is returned into (13.18.2.4 GR1 b)): it holds
      *>       "any-le" of "any-length" -> any-leGH
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P8110G.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS C8110G.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE C8110G.
       01 Y8 PIC X(8) VALUE "ABCDEFGH".
       01 N8 PIC 9(8) VALUE 12345678.
       01 YG.
          05 YG1 PIC X(8) VALUE "ABCDEFGH".
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE C8110G "NEW" RETURNING O
           INVOKE O "RX" RETURNING Y8(1:2)
           DISPLAY "E1 " Y8
           MOVE "ABCDEFGH" TO Y8
           INVOKE O "RX" RETURNING Y8(3:5)
           DISPLAY "E2 " Y8
           MOVE "ABCDEFGH" TO Y8
           INVOKE O "RN" RETURNING Y8(2:4)
           DISPLAY "E3 " Y8
           INVOKE O "RN" RETURNING N8(1:4)
           DISPLAY "E4 " N8
           INVOKE O "RX" RETURNING YG(5:4)
           DISPLAY "E5 " YG
           MOVE "ABCDEFGH" TO Y8
           INVOKE O "RA" RETURNING Y8(1:6)
           DISPLAY "E6 " Y8
           STOP RUN.
       END PROGRAM P8110G.

       IDENTIFICATION DIVISION.
       CLASS-ID. C8110G INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. RX.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC X(4).
       PROCEDURE DIVISION RETURNING L.
           MOVE "ret4" TO L.
       END METHOD RX.
       METHOD-ID. RN.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC 9(4).
       PROCEDURE DIVISION RETURNING L.
           MOVE 77 TO L.
       END METHOD RN.
       METHOD-ID. RA.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC X ANY LENGTH.
       PROCEDURE DIVISION RETURNING L.
           MOVE "any-length" TO L.
       END METHOD RA.
       END OBJECT.
       END CLASS C8110G.
