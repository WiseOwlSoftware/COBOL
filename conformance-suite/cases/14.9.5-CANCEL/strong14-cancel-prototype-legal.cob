      *>--- conformance-case
      *> id: strong14-cancel-prototype-legal
      *> rules: [SR-14.9.5.3-3, 2014-SR-14.9.5.2-3,
      *>    2002-SR-14.8.5.2-3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:14.9.5.3 SR3: "Program-prototype-name-1 shall be a
      *> program prototype specified in the REPOSITORY paragraph." (The
      *> 2014 and 2002 CANCEL statements state the same.) The CANCEL
      *> statement names a program prototype that the REPOSITORY
      *> paragraph specifies; S14CP2 is a prototype of the group that
      *> it does not specify. The control of the flagged test. Fails if
      *> the statement is refused.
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
           CANCEL S14CP1.
           DISPLAY "CANCEL PROTOTYPE".
           GOBACK.
       END PROGRAM S14CPM.
