      *>--- conformance-case
      *> id: value-thru-end-beyond-the-picture
      *> rules: [SR-13.18.63.3-2, 2014-SR-13.18.63.2-2,
      *>    2002-SR-13.16.61.2-2, 1985-SR-VI.5.15.3-3]
      *> flag: {kind: syntax, at: {from: 85},
      *>    why: "the source text shows it"}
      *> control: value-thru-end-beyond-the-picture-control
      *> source-format: fixed
      *>---
      *> §2002:13.16.61.2 SR2: "all literals in the VALUE clause shall
      *> be numeric and have a value that is within the range of values
      *> indicated by the PICTURE clause or the USAGE clause."
      *> §1985:VI.5.15.3 SR3, §2014:13.18.63.2 SR2 and §2023:13.18.63.3
      *> SR2 say it too.
      *> The literal before THRU, 5, is inside PICTURE 9(2); the
      *> literal after it, 123, is outside. A compiler that checks the
      *> first literal of a THRU pair only accepts it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VTHRU.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W PIC 9(2) VALUE 12.
<<         88  W-IN VALUE 5 THRU 123.
       PROCEDURE DIVISION.
       MAIN-P.
           IF W-IN DISPLAY "IN THE RANGE".
           STOP RUN.
