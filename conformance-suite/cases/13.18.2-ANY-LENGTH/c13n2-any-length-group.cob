      *>--- conformance-case
      *> id: c13n2-any-length-group
      *> rules: [SR-13.18.2.3-2, 2014-SR-13.18.2.2-2,
      *>    2002-SR-13.16.2.2-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: c13n2-any-length-group-ok
      *> source-format: fixed
      *>---
      *> §2023:13.18.2.3 SR2: "The ANY LENGTH clause may be specified only
      *> in an elementary level 1 entry in the linkage section of a
      *> function, of a contained program, or of a method that is not a
      *> property method."
      *> The level 1 entry with the clause has a subordinate entry, so it
      *> is not elementary. Such an entry writes no PICTURE clause, which
      *> SR1 asks of it too: no program can break SR2 this way and keep
      *> SR1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13N2AGM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "C13N2AGS" USING A
           DISPLAY "DONE"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13N2AGS.
       DATA DIVISION.
       LINKAGE SECTION.
<<     01 L ANY LENGTH.
          05 E PIC X.
       PROCEDURE DIVISION USING L.
       S-P.
           EXIT PROGRAM.
       END PROGRAM C13N2AGS.
       END PROGRAM C13N2AGM.
