      *>--- conformance-case
      *> id: initialize_low_values_of_the_program_sequence
      *> rules: [GR-11.9.10.4-5, GR-12.3.7.4-9]
      *> accept: {from: 2023}
      *> requires: [A.3-15]
      *> source-format: fixed
      *>---
      *> §2023:11.9.10.4 GR5 d): "If LOW-VALUES is specified, the
      *> alphanumeric low value character is the
      *> specified-fill-character." §2023:12.3.7.4 GR9: "The
      *> character that has the lowest ordinal position in the
      *> program collating sequence is associated with the
      *> figurative constant LOW-VALUE". The first character of the
      *> sequence AL is Z.
      *> Fails if the fill is the lowest character of the native
      *> set.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M108IL.
       OPTIONS.
           INITIALIZE ALL TO LOW-VALUES.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS AL.
       SPECIAL-NAMES.
           ALPHABET AL IS "ZYX".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(3).
       PROCEDURE DIVISION.
       MAIN-P.
           IF A = "ZZZ" DISPLAY "THE LOWEST OF THE SEQUENCE"
           ELSE DISPLAY "ANOTHER FILL" END-IF
           STOP RUN.
