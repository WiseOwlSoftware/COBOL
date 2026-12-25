      *>--- conformance-case
      *> id: pb1547-data-address-receiving-set-down-by-control
      *> rules: [2002-SR-8.4.2.11.2-5, 2014-SR-8.4.2.11.2-6,
      *>    SR-8.4.3.11.3-5]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of pb1547-data-address-receiving-set-down-by:
      *> the receiving operand is a data-pointer. It goes one byte
      *> up and one down, so W is the storage of V again.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M108DA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P USAGE POINTER.
       01 V PIC X(4) VALUE "ABCD".
       01 W PIC X(4) BASED.
       PROCEDURE DIVISION.
       MAIN-P.
           SET P TO ADDRESS OF V
           SET P UP BY 1
           SET P DOWN BY 1
           SET ADDRESS OF W TO P
           DISPLAY W
           STOP RUN.
