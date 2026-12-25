      *>--- conformance-case
      *> id: 2014-SR-13_18_2_2-2
      *> rules: [SR-13.18.2.3-2, 2014-SR-13.18.2.2-2,
      *>    2002-SR-13.16.2.2-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2014-SR-13_18_2_2-2-ok
      *> source-format: fixed
      *>---
      *> §2023:13.18.2.3 SR2: "The ANY LENGTH clause may be specified
      *> only in an elementary level 1 entry in the linkage section of
      *> a function, of a contained program, or of a method that is not
      *> a property method." (§2002:13.16.2.2 SR1 and §2014:13.18.2.2
      *> SR2 say the same.)
      *> This leg: a level 77 entry in the linkage section of a
      *> contained program. It is elementary, but no level 1 entry. A
      *> compiler that refuses the levels 2 to 49 only accepts it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALL77.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "SUB77" USING W
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUB77.
       DATA DIVISION.
       LINKAGE SECTION.
<<     77  L PIC X ANY LENGTH.
       PROCEDURE DIVISION USING L.
       SUB-P.
           DISPLAY "GOT " L
           EXIT PROGRAM.
       END PROGRAM SUB77.
       END PROGRAM ALL77.
