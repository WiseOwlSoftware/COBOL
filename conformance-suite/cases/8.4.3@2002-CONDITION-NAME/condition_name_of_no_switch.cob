      *>--- conformance-case
      *> id: condition_name_of_no_switch
      *> rules: [2002-SR-8.4.3.2-1, 2014-SR-8.4.3.2-1, SR-8.4.4.3-1]
      *> source-format: fixed
      *>---
      *> §2002:8.4.3.2 SR1: "Condition-name-1 shall be associated with
      *> a switch-name in the SPECIAL-NAMES paragraph."
      *> SW-UP is the whole condition of the IF statement, and the
      *> program associates it with no switch and defines it as no
      *> condition-name of a data item either, so the source is
      *> illegal whatever switches an implementation has.
      *> Fails if the program is translated.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SWNONE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF SW-UP DISPLAY W END-IF
           STOP RUN.
