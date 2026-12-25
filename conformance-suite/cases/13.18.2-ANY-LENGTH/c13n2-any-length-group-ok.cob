      *>--- conformance-case
      *> id: c13n2-any-length-group-ok
      *> rules: [SR-13.18.2.3-2, 2014-SR-13.18.2.2-2,
      *>    2002-SR-13.16.2.2-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of c13n2-any-length-group: the same program without
      *> the violation, accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13N2AGMK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "C13N2AGSK" USING A
           DISPLAY "DONE"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13N2AGSK.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC X ANY LENGTH.
       PROCEDURE DIVISION USING L.
       S-P.
           EXIT PROGRAM.
       END PROGRAM C13N2AGSK.
       END PROGRAM C13N2AGMK.
