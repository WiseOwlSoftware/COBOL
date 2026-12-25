      *>--- conformance-case
      *> id: pb153-set-address-strong-to-unrestricted-control
      *> rules: [SR-14.9.39.3-19, 2014-GR-8.4.2.11.3-2,
      *>    2014-SR-14.9.35.2-19, 2002-SR-14.8.35.2-19]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> Control of pb153-set-address-strong-to-unrestricted:
      *> identifier-6 is restricted to the type of data-name-1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB153N3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TPT TYPEDEF STRONG.
          05 F PIC 9(4).
       01 V TYPE TPT BASED.
       01 PT TYPEDEF USAGE POINTER TO TPT.
       01 Q TYPE PT.
       PROCEDURE DIVISION.
       MAIN.
           SET ADDRESS OF V TO Q.
           DISPLAY "DONE"
           STOP RUN.
