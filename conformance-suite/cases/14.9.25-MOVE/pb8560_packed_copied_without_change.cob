      *>--- conformance-case
      *> id: pb8560_packed_copied_without_change
      *> rules: [2014-GR-14.9.24.3-6, GR-14.9.25.4-6]
      *> accept: {from: 2014}
      *> requires: [A.3-23]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB8560 - a PACKED-DECIMAL item moved to one of the same
      *> description arrives byte for byte. §2014:14.9.24.3 GR6c and
      *> §2023:14.9.25.4 GR6c: "When the receiving data item is
      *> described with the same usage specification as the sending
      *> operand, the data in the sending operand is transferred to the
      *> receiving data item without change". So the bytes of the
      *> receiver, read through a REDEFINES, are the sender's.
      *>  ZERO   X"000D", zero with the sign nibble D (negative).
      *>  NIB-B  X"012B", -12 with the other negative nibble a packed
      *>         file can hold (the representation is the implementor's,
      *>         §2023:13.18.60.4 GR11).
      *>  MINUS  X"012D", -12.
      *>  TABLE  a subscripted element of the same description.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8560PC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  GA.
           05  PA      PIC S9(3) PACKED-DECIMAL.
       01  XA REDEFINES GA PIC XX.
       01  GB.
           05  PB      PIC S9(3) PACKED-DECIMAL.
       01  XB REDEFINES GB PIC XX.
       01  TB.
           05  TP      PIC S9(3) PACKED-DECIMAL OCCURS 2.
       01  XT REDEFINES TB PIC X(4).
       01  I           PIC 9 VALUE 2.
       PROCEDURE DIVISION.
       P0.
           MOVE X"000D" TO XA.
           MOVE 5 TO PB.
           MOVE PA TO PB.
           IF XB = X"000D" DISPLAY "ZERO  [SAME]"
           ELSE DISPLAY "ZERO  [CHANGED]".
           MOVE X"012B" TO XA.
           MOVE PA TO PB.
           IF XB = X"012B" DISPLAY "NIB-B [SAME]"
           ELSE DISPLAY "NIB-B [CHANGED]".
           MOVE X"012D" TO XA.
           MOVE PA TO PB.
           IF XB = X"012D" AND PB = -12 DISPLAY "MINUS [SAME]"
           ELSE DISPLAY "MINUS [CHANGED]".
           MOVE 1 TO TP(1) TP(2).
           MOVE X"000D" TO XA.
           MOVE PA TO TP(I).
           MOVE TP(I) TO TP(1).
           IF XT = X"000D000D" DISPLAY "TABLE [SAME]"
           ELSE DISPLAY "TABLE [CHANGED]".
           STOP RUN.
