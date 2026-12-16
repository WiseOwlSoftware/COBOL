      *>--- conformance-case
      *> id: suite02-picture-period-then-space-then-separator
      *> rules: [2002-SR-13.16.38.2-8, 2002-SR-8.3.2-8]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.38.2 SR8: "If the symbol ',' or the symbol '.' is
      *> the last symbol of character-string-1, the PICTURE clause shall
      *> be the last clause of the data description entry and shall be
      *> followed immediately by the separator period." §2002:8.3.2 SR8:
      *> "The separator space may optionally immediately precede all
      *> separators except:" the three cases it lists, none of which is
      *> the separator period. So PICTURE ZZ9. followed by a space and
      *> the separator period is legal; the informative §2002:F.2 item
      *> 101 says the same: "one or more spaces may precede the
      *> following separator period".
      *> Derivation: ZZ9. is a numeric edited item of three digit
      *> positions and a decimal point; 5 moved to it prints as two
      *> spaces, 5 and the point.
      *>   EDITED=[  5.]
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TW2PIC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  EDITED PIC ZZ9. .
       PROCEDURE DIVISION.
           MOVE 5 TO EDITED.
           DISPLAY "EDITED=[" EDITED "]".
           STOP RUN.
