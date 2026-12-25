*>--- conformance-case
*> id: source-computer-name-with-its-period
*> rules: [FMT-12.3.5.2, SR-12.3.5.3-1, 2014-FMT-12.3.4.1,
*>    2014-SR-12.3.4.2-1, 2002-FMT-12.2.4.1, 2002-SR-12.2.4.2-1]
*> accept: {from: 2002}
*> source-format: free
*>---
      *> The control of pb3370-source-computer-period-missing: the same program, and the computer-name is followed by
      *> its period.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SCNPERC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
*> <<
       SOURCE-COMPUTER. SUITE-COMPUTER.
       OBJECT-COMPUTER. SUITE-COMPUTER.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "SCNPERC".
           STOP RUN.
