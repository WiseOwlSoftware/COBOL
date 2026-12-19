      *>--- conformance-case
      *> id: pb7450-debugging-line-between-source-and-object-computer
      *> rules: [2002-SR-6.2.7-p2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:6.2.7: "A debugging line is permitted anywhere in a
      *> compilation unit after the SOURCE-COMPUTER paragraph." The
      *> OBJECT-COMPUTER paragraph below is written on a debugging line
      *> after that paragraph: in its place at 2002, where COBOL-85
      *> refused it (§1985:VI.7.3: "only permitted in the separately
      *> compiled program after the OBJECT-COMPUTER paragraph"; a program
      *> may omit that paragraph). Under WITH DEBUGGING MODE both
      *> debugging lines are source (§2002:6.2.7 p3), so the program
      *> displays DEBUG and then MAIN (kb/Work PB7450).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7450B.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. SUITE-COMPUTER WITH DEBUGGING MODE.
      DOBJECT-COMPUTER. SUITE-COMPUTER.
       PROCEDURE DIVISION.
      D    DISPLAY "DEBUG".
           DISPLAY "MAIN".
           STOP RUN.
