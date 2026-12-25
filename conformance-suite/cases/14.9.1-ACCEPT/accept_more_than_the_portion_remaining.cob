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
      *> X100 has 100 characters and a line of the input 130: the ten
      *> letters A to J, 13 times. A device that transfers fewer than
      *> 100 characters at a time fills X100 in several transfers, and
      *> the last of them may be longer than the portion that remains.
      *> In every case the last ten characters of X100 are A to J, and
      *> the item beside it keeps its value.
      *> Fails if the last transfer is stored whole, or is left out
      *> because it does not fit.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M504ACR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 X100 PIC X(100) VALUE ALL ".".
          05 AF PIC X(3) VALUE "XYZ".
       01 R REDEFINES G.
          05 FILLER PIC X(90).
          05 LAST-TEN PIC X(10).
          05 FILLER PIC X(3).
       PROCEDURE DIVISION.
       MAIN-P.
           ACCEPT X100
           DISPLAY "[" LAST-TEN "][" AF "]"
           STOP RUN.
