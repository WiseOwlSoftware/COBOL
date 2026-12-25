      *>--- conformance-case
      *> id: space_in_a_national_item
      *> rules: [GR-8.3.3.6.4-5, 2014-GR-8.3.1.2.5.3-4,
      *>    2002-GR-8.3.1.2.5.3-4]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:8.3.1.2.5.3 GR4 (§2014:8.3.1.2.5.3 GR4, §2023:8.3.3.6.4
      *> GR5): "The space format represents one or more of the character
      *> space in the computer's runtime coded character set." The item is
      *> national, so its three characters are the national space.
      *> Fails if the item is filled with alphanumeric spaces.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NATSPACE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-N PIC N(3) VALUE N"ABC".
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE SPACES TO W-N
           IF W-N = N"   "
               DISPLAY "NATIONAL SPACE"
           ELSE
               DISPLAY "NOT NATIONAL SPACE"
           END-IF
           STOP RUN.
