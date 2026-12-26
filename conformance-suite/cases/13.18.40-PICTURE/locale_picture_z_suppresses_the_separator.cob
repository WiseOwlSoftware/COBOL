      *>--- conformance-case
      *> id: locale_picture_z_suppresses_the_separator
      *> rules: [GR-13.18.40.5-15, 2014-GR-13.18.40.4-15,
      *>    2002-GR-13.16.38.4-15]
      *> accept: {from: 2002}
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2023:13.18.40.5 rule 15 a) (§2014:13.18.40.4,
      *> §2002:13.16.38.4): with Z "the space character is placed into
      *> any character position immediately preceding whichever of the
      *> following is encountered first", here the first position with
      *> no zero suppression, the 9.
      *> L has a grouping separator within the seven digits of 1234567
      *> (the harness promises it): the text then takes 8 positions or
      *> more, right justified in 20 (rule 14 a), so position 13 is no
      *> space. With 5 the six suppressed zeros and the separator
      *> among them are spaces: positions 1 to 19.
      *> Fails if only the zeros are replaced: the separator stands
      *> before the 5.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOCZGRP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE L IS SUITE-OTHER-LC-MONETARY-GROUP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  E PIC Z(6)9 LOCALE IS L SIZE IS 20 USAGE NATIONAL.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 1234567 TO E
           IF E (13:1) = SPACE
               DISPLAY "NO SEPARATOR AMONG SEVEN DIGITS"
           ELSE
               DISPLAY "A SEPARATOR AMONG SEVEN DIGITS"
           END-IF
           MOVE 5 TO E
           IF E (1:19) = SPACES
               DISPLAY "SPACES BEFORE THE DIGIT"
           ELSE
               DISPLAY "SOMETHING BEFORE THE DIGIT"
           END-IF
           IF E (20:1) = N"5"
               DISPLAY "THE DIGIT IS LAST"
           ELSE
               DISPLAY "THE DIGIT IS NOT LAST"
           END-IF
           STOP RUN.
