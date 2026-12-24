      *>--- conformance-case
      *> id: computer_name_that_is_no_reserved_word
      *> rules: [2002-SR-8.3.1.1.3-p1, 2002-SR-8.3.1.1-1,
      *>    2014-SR-8.3.1.1.3-p1, 2014-SR-8.3.1.1-1,
      *>    SR-8.3.2.4.1-p1, SR-8.3.2.1-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of reserved-word-as-a-computer-name: the name of
      *> the computer is no reserved word.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RSVSYSC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. SUITE-COMPUTER.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK".
           STOP RUN.
