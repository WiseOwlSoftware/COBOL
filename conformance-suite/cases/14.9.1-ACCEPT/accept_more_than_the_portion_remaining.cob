      *>--- conformance-case
      *> id: accept_more_than_the_portion_remaining
      *> rules: [GR-14.9.1.4-4, 2014-GR-14.9.1.3-4,
      *>    2002-GR-14.8.1.3-4, 1985-GR-VI.6.5.4-4]
      *> accept: {from: 85}
      *> stdin: accept_more_than_the_portion_remaining.in
      *> source-format: fixed
      *>---
      *> §2023:14.9.1.4 GR4 b): "If the size of the transferred
      *> data exceeds the size of the receiving data item (or the
      *> portion of the receiving data item not yet occupied by
      *> transferred data), only the leftmost characters of the
      *> transferred data are stored in the receiving data item (or in
      *> the portion remaining)." The earlier editions say the same.
      *> X100 has 100 characters. The first line of the input has 80,
      *> the ten letters A to J 8 times, and every later line 130, the
      *> letters 13 times. A device whose transfer is a line stores the
      *> 80 characters and requests more; the second line exceeds the 20
      *> positions that remain. A device that transfers fewer characters
      *> at a time fills X100 in more transfers.
      *> In every case the last twenty characters of X100 are A to J
      *> twice, and the item beside it keeps its value.
      *> Fails if a transfer that exceeds the portion remaining is
      *> stored whole, or is left out because it does not fit.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M504ACR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 X100 PIC X(100) VALUE ALL ".".
          05 AF PIC X(3) VALUE "XYZ".
       01 R REDEFINES G.
          05 FILLER PIC X(80).
          05 LAST-TWENTY PIC X(20).
          05 FILLER PIC X(3).
       PROCEDURE DIVISION.
       MAIN-P.
           ACCEPT X100
           DISPLAY "[" LAST-TWENTY "][" AF "]"
           STOP RUN.
