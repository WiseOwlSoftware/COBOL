      *>--- conformance-case
      *> id: value-false-literal-beyond-the-picture
      *> rules: [SR-13.18.63.3-2, 2014-SR-13.18.63.2-2,
      *>    2002-SR-13.16.61.2-2]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: value-false-literal-beyond-the-picture-control
      *> source-format: fixed
      *>---
      *> §2002:13.16.61.2 SR2: "all literals in the VALUE clause shall
      *> be numeric and have a value that is within the range of values
      *> indicated by the PICTURE clause or the USAGE clause."
      *> §2014:13.18.63.2 SR2 and §2023:13.18.63.3 SR2 say it too.
      *> The value 5 is inside PICTURE 9(2); the literal of the phrase
      *> WHEN SET TO FALSE, 123, is outside. A compiler that checks the
      *> values of the condition-name only accepts it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VFALSE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W PIC 9(2) VALUE 5.
<<         88  W-FIVE VALUE 5 WHEN SET TO FALSE 123.
       PROCEDURE DIVISION.
       MAIN-P.
           SET W-FIVE TO FALSE
           IF W = 12
               DISPLAY "W IS 12"
           END-IF
           STOP RUN.
