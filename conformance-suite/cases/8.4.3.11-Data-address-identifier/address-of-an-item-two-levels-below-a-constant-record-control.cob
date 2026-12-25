      *>--- conformance-case
      *> id: address-of-an-item-two-levels-below-a-constant-record-control
      *> rules: [2014-SR-8.4.2.11.2-3, SR-8.4.3.11.3-3]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> The control of
      *> address-of-an-item-two-levels-below-a-constant-record: the
      *> same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ADCRTW-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CR CONSTANT RECORD.
          05 CR-G.
             10 CR-A PIC X(4) VALUE "ABCD".
       01 OREC.
          05 OR-G.
             10 OR-A PIC X(4) VALUE "EFGH".
       01 B PIC X(4) BASED.
       01 P USAGE POINTER.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET P TO ADDRESS OF OR-A
           SET ADDRESS OF B TO P
           DISPLAY B
           STOP RUN.
       END PROGRAM ADCRTW-C.
