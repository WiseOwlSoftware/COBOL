      *>--- conformance-case
      *> id: suite02-debugging-line-after-source-computer
      *> rules: [2002-SR-6.2.7-p2, 2002-SR-6.3.4-p2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:6.2.7: "A debugging line is permitted anywhere in a
      *> compilation unit after the SOURCE-COMPUTER paragraph." The
      *> debugging line below follows the paragraph, and with no WITH
      *> DEBUGGING MODE clause it has the characteristics of a comment
      *> line (§2002:6.2.7 p3), so the program displays MAIN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TW2DBA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. SUITE-COMPUTER.
      D    *> a debugging line after SOURCE-COMPUTER
       PROCEDURE DIVISION.
           DISPLAY "MAIN".
           STOP RUN.
