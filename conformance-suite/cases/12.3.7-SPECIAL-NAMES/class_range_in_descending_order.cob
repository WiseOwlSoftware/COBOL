      *>--- conformance-case
      *> id: class_range_in_descending_order
      *> rules: [GR-12.3.7.4-12, 2014-GR-12.3.6.3-12,
      *>    2002-GR-12.2.6.3-12]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:12.3.7.4 GR12 (§2014:12.3.6.3 GR12, §2002:12.2.6.3
      *> GR12): "The contiguous characters specified by a given THROUGH
      *> phrase may specify characters of the native character set in
      *> either ascending or descending sequence."
      *> The class is "E" THRU "C". C, D and E are in it, and B and F,
      *> the letters next to its ends, are not.
      *> Fails if a descending range has its two ends alone (D is not
      *> in the class), is empty, or goes past an end.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P7B3CLS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CLASS DOWNWARD IS "E" THRU "C".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W-C PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "LETTER B"
           MOVE "B" TO W-C
           PERFORM SHOW-CLASS
           DISPLAY "LETTER C"
           MOVE "C" TO W-C
           PERFORM SHOW-CLASS
           DISPLAY "LETTER D"
           MOVE "D" TO W-C
           PERFORM SHOW-CLASS
           DISPLAY "LETTER E"
           MOVE "E" TO W-C
           PERFORM SHOW-CLASS
           DISPLAY "LETTER F"
           MOVE "F" TO W-C
           PERFORM SHOW-CLASS
           STOP RUN.
       SHOW-CLASS.
           IF W-C IS DOWNWARD
               DISPLAY "  IN THE CLASS"
           ELSE
               DISPLAY "  NOT IN IT"
           END-IF.
