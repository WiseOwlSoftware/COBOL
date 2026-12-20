      *>--- conformance-case
      *> id: pb7450-debugging-line-before-source-computer
      *> rules: [2002-SR-6.2.7-p2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:6.2.7: "A debugging line is permitted anywhere in a
      *> compilation unit after the SOURCE-COMPUTER paragraph." The
      *> debugging line below stands in the ENVIRONMENT DIVISION before
      *> that paragraph, so the program is refused at the line, mode or
      *> no mode (kb/Work PB7450); its control is
      *> suite02-debugging-line-after-source-computer.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7450A.
       ENVIRONMENT DIVISION.
      D    DISPLAY "BEFORE SOURCE-COMPUTER".
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. SUITE-COMPUTER.
       PROCEDURE DIVISION.
           DISPLAY "MAIN".
           STOP RUN.
