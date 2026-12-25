      *>--- conformance-case
      *> id: copy-replacing-ignores-the-case-of-words-85
      *> rules: [1985-GR-XII.2.4-5, 1985-GR-III.2-p316,
      *>    1985-GR-III.2-p331]
      *> accept: [85]
      *> files: [CPYCASE.cpy]
      *> source-format: fixed
      *>---
      *> §1985:XII.2.4 GR5b: "Each lowercase letter is equivalent to the
      *> corresponding uppercase letter as specified for the COBOL
      *> character set."
      *> The library text holds tag-x, TAG-Y and display Tag-Z "ON"; the
      *> REPLACING phrase names them TAG-X, tag-y and ==DISPLAY TAG-Z
      *> "ON"==. Each matches, so the program shows the three literals.
      *> The three words are also data-names of the program, so a
      *> compiler that compares them letter by letter shows OLD-X, OLD-Y
      *> or OLD-Z instead.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CPYCASEP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TAG-X PIC X(5) VALUE "OLD-X".
       01  TAG-Y PIC X(5) VALUE "OLD-Y".
       01  TAG-Z PIC X(5) VALUE "OLD-Z".
       PROCEDURE DIVISION.
       M-P.
           COPY CPYCASE REPLACING TAG-X BY "NEW-X"
                                  tag-y BY "NEW-Y"
                                  ==DISPLAY TAG-Z "ON"==
                                      BY ==DISPLAY "NEW-Z "==.
           STOP RUN.
