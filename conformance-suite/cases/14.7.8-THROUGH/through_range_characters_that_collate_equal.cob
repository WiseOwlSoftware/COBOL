      *>--- conformance-case
      *> id: through_range_characters_that_collate_equal
      *> rules: [GR-14.7.8-2, 2014-GR-14.7.7-2, 2002-GR-14.6.7-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:14.7.8 GR2 (§2014:14.7.7, §2002:14.6.7): "The range of
      *> values includes all values collating at the starting value and
      *> all successive ascending values in the applicable collating
      *> sequence up to and including all values collating at the ending
      *> value."
      *> In the alphabet TIE the letters A and a have one position, B
      *> the next, C and c the third, D the fourth. The range A THROUGH
      *> C holds a, which collates at the starting value, and c, which
      *> collates at the ending value, and not D. Each letter is tested
      *> with a condition-name and with an EVALUATE statement.
      *> Fails if the range holds only the characters that are named at
      *> its ends and those of the positions between.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M504THT.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET TIE IS "A" ALSO "a" "B" "C" ALSO "c" "D".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 C PIC X.
          88 IN-RANGE VALUE "A" THROUGH "C" IN TIE.
       01 V PIC X.
       01 W PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "A" TO C
           PERFORM SHOW
           MOVE "a" TO C
           PERFORM SHOW
           MOVE "B" TO C
           PERFORM SHOW
           MOVE "C" TO C
           PERFORM SHOW
           MOVE "c" TO C
           PERFORM SHOW
           MOVE "D" TO C
           PERFORM SHOW
           STOP RUN.
       SHOW.
           MOVE "-" TO V W
           IF IN-RANGE MOVE "V" TO V END-IF
           EVALUATE C
               WHEN "A" THROUGH "C" IN TIE MOVE "W" TO W
           END-EVALUATE
           DISPLAY C " " V W.
