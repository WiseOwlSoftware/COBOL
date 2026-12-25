      *>--- conformance-case
      *> id: 2002-SR-12_2_4_2-1
      *> rules: [2002-SR-12.2.4.2-1, 2014-FMT-12.3.4.1,
      *>    2014-SR-12.3.4.2-1, SR-12.3.5.3-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:12.2.4.2 SR1 (§2014:12.3.4.2 SR1, §2023:12.3.5.3 SR1):
      *> with nothing specified in the SOURCE-COMPUTER paragraph, its
      *> second period "may be omitted". SRCCOMP omits it and SRCCOM2
      *> writes it: it may be omitted, it need not be. SRCCOM3 specifies
      *> a computer-name and writes the period that is required there;
      *> it is the control of pb3370-source-computer-period-missing.
      *> Fails if a compiler requires the period of the empty paragraph,
      *> or refuses it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRCCOMP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-MSG PIC X(11) VALUE "SRC-COMP OK".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY W-MSG
           CALL "SRCCOM2"
           CALL "SRCCOM3"
           STOP RUN.
       END PROGRAM SRCCOMP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRCCOM2.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. .
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "BOTH PERIODS OK"
           GOBACK.
       END PROGRAM SRCCOM2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRCCOM3.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. SUITE-COMPUTER.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "NAME AND PERIOD OK"
           GOBACK.
       END PROGRAM SRCCOM3.
