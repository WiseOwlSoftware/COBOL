      *>--- conformance-case
      *> id: section_without_a_number_behind_a_numbered_one
      *> rules: [1985-SR-XVI.3.2.3-2]
      *> accept: [85]
      *> requires: [segment-numbers-removed-2002]
      *> source-format: fixed
      *>---
      *> §1985:XVI.3.2.3 SR2: "If the segment-number is omitted from the
      *> section header, the segment-number is assumed to be 0." So
      *> SUB-SEC, which follows a section of number 60, is of the
      *> permanent segment: its altered GO TO stays altered for the
      *> second PERFORM. A compiler that takes over the number of the
      *> section before makes SUB-SEC independent, gives it its initial
      *> state again, and prints FIRST twice.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SEGOMIT.
       PROCEDURE DIVISION.
       IND-SEC SECTION 60.
       I-1.
           GO TO M-1.
       SUB-SEC SECTION.
       S-1.
           GO TO S-2.
       S-2.
           DISPLAY "FIRST".
           GO TO S-4.
       S-3.
           DISPLAY "ALTERED".
       S-4.
           EXIT.
       MAIN-SEC SECTION 10.
       M-1.
           PERFORM SUB-SEC.
           ALTER S-1 TO PROCEED TO S-3.
           PERFORM SUB-SEC.
           STOP RUN.
