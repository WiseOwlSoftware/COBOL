      *>--- conformance-case
      *> id: numeric_item_of_usage_national_in_reference_modification
      *> rules: [2002-GR-8.4.2.3.3-3, 2014-GR-8.4.2.3.3-3,
      *>    GR-8.4.3.3.4-3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:8.4.2.3.3 GR3: an item "explicitly or implicitly
      *> described as usage NATIONAL" whose category is other than
      *> national is operated upon "as if it were redefined as a data
      *> item of class and category national of the same size".
      *> E has the USAGE clause itself, N has it from its group
      *> (§2002:13.16.57), and M is in a GROUP-USAGE NATIONAL group.
      *> Each has the value 5 in three digits. The slice of the three
      *> characters is national: it is equal to N"005", and to 5 it is
      *> not, for 5 is compared as the character 5 and two spaces. A
      *> compiler that keeps the slice numeric finds it equal to 5.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NATSLICE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 E PIC 9(3) USAGE NATIONAL VALUE 5.
       01 G USAGE NATIONAL.
          05 N PIC 9(3) VALUE 5.
       01 H GROUP-USAGE NATIONAL.
          05 M PIC 9(3) VALUE 5.
       PROCEDURE DIVISION.
       MAIN-P.
           IF E (1:3) = N"005" DISPLAY "E 005"
               ELSE DISPLAY "E NOT" END-IF
           IF E (1:3) = 5 DISPLAY "E 5" ELSE DISPLAY "E NOT 5" END-IF
           IF N (1:3) = N"005" DISPLAY "N 005"
               ELSE DISPLAY "N NOT" END-IF
           IF N (1:3) = 5 DISPLAY "N 5" ELSE DISPLAY "N NOT 5" END-IF
           IF M (1:3) = N"005" DISPLAY "M 005"
               ELSE DISPLAY "M NOT" END-IF
           IF M (1:3) = 5 DISPLAY "M 5" ELSE DISPLAY "M NOT 5" END-IF
           STOP RUN.
