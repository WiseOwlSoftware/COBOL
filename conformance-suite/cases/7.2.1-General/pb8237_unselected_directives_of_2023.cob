      *>--- conformance-case
      *> id: pb8237_unselected_directives_of_2023
      *> rules: [SR-7.2.1-p2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> At 2023 a DISPLAY directive with well-formed operands and a
      *> COBOL-WORDS directive that names words of the right
      *> categories are accepted in the false path of an IF directive
      *> (§2023:7.3.12.2; §2023:7.3.10.3 SR3, SR4). None is
      *> processed: nothing is transferred, and SUBTRACT stays
      *> reserved.
       >>IF 1 = 2
       >>COBOL-WORDS UNDEFINE "SUBTRACT"
       >>COBOL-WORDS RESERVE "WIBBLE"
       >>COBOL-WORDS EQUATE "ADD" WITH "PLUSX"
       >>END-IF
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8237S.
       PROCEDURE DIVISION.
       MAIN-PARAGRAPH.
       >>IF 1 = 2
       >>DISPLAY "A" ZZ + 1 UPON LISTING
       >>END-IF
           DISPLAY "OK".
           STOP RUN.
