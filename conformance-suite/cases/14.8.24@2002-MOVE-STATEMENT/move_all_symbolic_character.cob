      *>--- conformance-case
      *> id: move_all_symbolic_character
      *> rules: [2002-GR-14.8.24.3-5, 2014-GR-14.9.24.3-7,
      *>    GR-14.9.25.4-7, 2014-GR-8.3.1.2.5.3-1,
      *>    2002-GR-8.3.1.2.5.3-1, GR-8.3.3.6.4-1, GR-8.3.3.6.4-10,
      *>    2014-GR-8.3.1.2.5.3-9, 2002-GR-8.3.1.2.5.3-9]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> Table 18 of §2002:14.8.24.3 GR5 and §2014:14.9.24.3 GR7,
      *> table 17 of §2023:14.9.25.4 GR7: ALL symbolic-character is
      *> alphanumeric where the symbolic character is alphanumeric
      *> and national where it is national, whatever the receiving
      *> operand.
      *> AB is character 66 of ISO/IEC 646, "A"; NB is character 67
      *> of UCS-4, "B" (the ordinal positions count from 1). The
      *> alphanumeric one is moved to alphanumeric items as it is,
      *> and to a national item with the conversion of an
      *> alphanumeric sender; the national one is moved to a national
      *> item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MOVSYMB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET ISO-A IS STANDARD-1
           ALPHABET ISO-N FOR NATIONAL IS UCS-4
           SYMBOLIC CHARACTERS AB IS 66 IN ISO-A
           SYMBOLIC CHARACTERS FOR NATIONAL NB IS 67 IN ISO-N.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X3 PIC X(3) VALUE "???".
       01 XE PIC XX/XX VALUE "?????".
       01 N3 PIC N(3) VALUE N"???".
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE ALL AB TO X3 XE
           DISPLAY "[" X3 "] [" XE "]"
           MOVE ALL AB TO N3
           IF N3 = N"AAA"
               DISPLAY "ALPHANUMERIC TO NATIONAL"
           ELSE
               DISPLAY "ALPHANUMERIC TO NATIONAL IS WRONG"
           END-IF
           MOVE ALL NB TO N3
           IF N3 = N"BBB"
               DISPLAY "NATIONAL TO NATIONAL"
           ELSE
               DISPLAY "NATIONAL TO NATIONAL IS WRONG"
           END-IF
           STOP RUN.
