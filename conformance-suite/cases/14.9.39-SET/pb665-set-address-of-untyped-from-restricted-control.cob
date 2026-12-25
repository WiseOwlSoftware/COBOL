      *>--- conformance-case
      *> id: pb665-set-address-of-untyped-from-restricted-control
      *> rules: [SR-14.9.39.3-19, 2014-SR-14.9.35.2-19,
      *>    2002-SR-14.8.35.2-19]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> Control of pb665-set-address-of-untyped-from-restricted: data-
      *> name-1 is an item of the type to which the data-pointer is
      *> restricted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB665N.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T-REC IS TYPEDEF STRONG.
          05 T-A PIC X(4).
          05 T-B PIC X(8).
       01 O-REC IS TYPEDEF.
          05 O-A PIC X(12).
       01 T-RP IS TYPEDEF USAGE POINTER TO T-REC.
       01 HOLDER TYPE T-REC.
       01 PS TYPE T-RP.
       01 PL USAGE POINTER.
       01 W PIC X(12) BASED.
       01 R3 TYPE O-REC BASED.
       01 R2 TYPE T-REC BASED.
       PROCEDURE DIVISION.
       MAIN.
           SET PS TO ADDRESS OF HOLDER
           SET ADDRESS OF R2 TO PS
           SET ADDRESS OF R2 TO PS
           SET ADDRESS OF W TO PL
           DISPLAY "DONE"
           STOP RUN.
