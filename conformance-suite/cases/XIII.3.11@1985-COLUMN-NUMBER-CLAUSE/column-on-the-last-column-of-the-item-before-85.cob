      *>--- conformance-case
      *> id: column-on-the-last-column-of-the-item-before-85
      *> rules: [1985-SR-XIII.3.11.3-2]
      *> flag: {kind: syntax, at: [85]}
      *> control: pb1222-column-overlap-ok
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.3.11.3 SR2: the items of a print line are such
      *> "that each printable item defined occupies a unique sequence
      *> of contiguous character positions." The first item takes the
      *> columns 1 to 5, and the second one begins in column 5. Fails
      *> if a compiler refuses only an item that begins before the
      *> last column of the one before it. In the control the second
      *> item begins in column 6.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M607CLF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "M607CLF.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WS-LC   PIC 99.
       01  WS-LC-X REDEFINES WS-LC PIC XX.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 20 LINES.
       01  DE-1 TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC X(5) VALUE "AAAAA".
<<         02  COLUMN 5 PIC X(2) VALUE "BB".
       PROCEDURE DIVISION.
       P-1.
           OPEN OUTPUT PRT.
           INITIATE R1.
           GENERATE DE-1.
           MOVE LINE-COUNTER TO WS-LC.
           DISPLAY "LINE-COUNTER " WS-LC-X.
           TERMINATE R1.
           CLOSE PRT.
           STOP RUN.
