      *>--- conformance-case
      *> id: w85_pb7151_computer_name_placeholder
      *> rules: [1985-GR-IV.4.2.2.1.2-1, 1985-SR-IV.4.2.2.1.2-p1,
      *>    1985-SR-VI.4.3.3-1, 1985-SR-VI.4.4.3-1, 1985-FMT-VI.4.3.2,
      *>    1985-FMT-XV.2.1.2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> A computer-name is a system-name (SR1 of VI.4.3.3 and of
      *> VI.4.4.3; GR1 of IV.4.2.2.1.2), a COBOL word of A-Z, 0-9 and
      *> interior hyphens (p1). The suite's placeholder, which the
      *> harness replaces with each compiler's declared computer-name
      *> (PB7151), is written in both computer-name slots, and the
      *> program translates and runs.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W85CMP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. SUITE-COMPUTER.
       OBJECT-COMPUTER. SUITE-COMPUTER.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "COMPUTER-NAME OK".
           STOP RUN.
