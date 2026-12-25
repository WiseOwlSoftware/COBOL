      *>--- conformance-case
      *> id: system_name_as_a_data_name_85
      *> rules: [1985-SR-IV.4.2.2.1-1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:IV.4.2.2.1 SR1b: "Function-names, system-names, and
      *> user-defined words form intersecting sets. The same COBOL word
      *> may be used as a function-name, as a system-name, and as a
      *> user-defined word." SUITE-COMPUTER is the computer-name of
      *> the program and the name of a data item: the harness writes
      *> the name the compiler defines over both.
      *> Fails if a word that the environment division has used as a
      *> system-name is refused as a data-name.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SYSDATA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. SUITE-COMPUTER.
       OBJECT-COMPUTER. SUITE-COMPUTER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  SUITE-COMPUTER PIC X(4) VALUE "DATA".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY SUITE-COMPUTER.
           STOP RUN.
