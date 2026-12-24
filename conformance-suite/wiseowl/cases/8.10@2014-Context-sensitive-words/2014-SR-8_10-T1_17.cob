      *>--- conformance-case
      *> id: 2014-SR-8_10-T1_17
      *> rules: [2014-SR-8.10-T1.17]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:8.10 Table 1 row 17: EOS is a keyword in the ERASE
      *> clause of a screen description entry. The line that writes it
      *> is legal COBOL-2014 of an optional element, the screen
      *> handling of §2014:A.4.1, which WiseOwl COBOL does not support
      *> (docs/CONFORMANCE.md section 5). WiseOwl COBOL recognizes the
      *> keyword there and refuses the element with COBOL1560; a
      *> compiler that supports screen handling accepts the program, so
      *> this test is of WiseOwl COBOL alone.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P1.
       DATA DIVISION.
       SCREEN SECTION.
       01 SG.
          05 SI1 ERASE EOS.
       PROCEDURE DIVISION.
           STOP RUN.
