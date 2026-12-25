      *>--- conformance-case
      *> id: content_thru_national_ascending
      *> rules: [SR-13.18.63.3-38, 2014-SR-13.18.63.2-31,
      *>    2002-SR-13.16.61.2-28, 2002-SR-13.16.61.2-5, 2014-SR-13.18.63.2-5]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> Control of content-thru-national-descending-flagged: the
      *> national literals ascend.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CTNATA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET NAT FOR NATIONAL IS N"A" N"B" N"C" N"D".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 QTY-REC.
          05 QTY PIC N.
<<         88 VALUES N"A" THRU N"C" IN NAT VALID.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE"
           STOP RUN.
