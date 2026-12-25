      *>--- conformance-case
      *> id: locale-picture-without-z-or-9
      *> rules: [2014-SR-13.18.40.2-30, 2002-SR-13.16.38.2-28,
      *>    SR-13.18.40.3-33, 2014-SR-13.18.40.2-32, SR-13.18.40.3-35]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: locale_picture_with_a_9
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2014:13.18.40.2 SR30, §2002:13.16.38.2 SR28 and
      *> §2023:13.18.40.3 SR33, of the LOCALE phrase:
      *> "Character-string-1 shall contain at least one of the symbols
      *> 'Z' or '9'."
      *> The picture on the marked line has neither. The control has a
      *> 9.
      *> Fails if the line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOCPZ9.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01 B1 PIC +$ LOCALE SIZE IS 20.
       01 N1 PIC 9.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 7 TO B1
           MOVE B1 TO N1
           IF N1 = 7
               DISPLAY "SEVEN"
           ELSE
               DISPLAY "WRONG"
           END-IF
           STOP RUN.
