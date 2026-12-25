      *>--- conformance-case
      *> id: pb237-cancel-prototype-undeclared
      *> rules: [SR-14.9.5.3-3, 2014-SR-14.9.5.2-3,
      *>    2002-SR-14.8.5.2-3]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: strong14-cancel-prototype-legal
      *> source-format: fixed
      *>---
      *> §2023:14.9.5.3 SR3: "Program-prototype-name-1 shall be a
      *> program prototype specified in the REPOSITORY paragraph."
      *> S14CP2 is a program prototype that the REPOSITORY paragraph
      *> does not specify. Fails if the marked line is accepted in
      *> silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14CP1 IS PROTOTYPE.
       PROCEDURE DIVISION.
       END PROGRAM S14CP1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14CP2 IS PROTOTYPE.
       PROCEDURE DIVISION.
       END PROGRAM S14CP2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14CPM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM S14CP1.
       PROCEDURE DIVISION.
<<         CANCEL S14CP2.
           DISPLAY "CANCEL PROTOTYPE".
           GOBACK.
       END PROGRAM S14CPM.
