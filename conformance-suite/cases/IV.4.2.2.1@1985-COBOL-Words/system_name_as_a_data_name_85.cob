      *>--- conformance-case
      *> id: system_name_as_a_data_name_85
      *> rules: [1985-SR-IV.4.2.2.1-1]
      *> accept: [85]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> NOT PORTABLE: the formation of a computer-name is the
      *> implementor's (§1985:IV.4.2.2.1.2 p1), so a conforming
      *> implementation may refuse HOST-1.
      *> §1985:IV.4.2.2.1 SR1b: "Function-names, system-names, and
      *> user-defined words form intersecting sets. The same COBOL word
      *> may be used as a function-name, as a system-name, and as a
      *> user-defined word." HOST-1 is the computer-name of the
      *> program and the name of a data item.
      *> Fails if a word that the environment division has used as a
      *> system-name is refused as a data-name.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SYSDATA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. HOST-1.
       OBJECT-COMPUTER. HOST-1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  HOST-1 PIC X(4) VALUE "DATA".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY HOST-1.
           STOP RUN.
