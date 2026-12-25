      *>--- conformance-case
      *> id: dde-picture-on-a-renames-entry
      *> rules: [2002-SR-13.14.2-8, 2014-SR-13.16.2-8, SR-13.16.3-8,
      *>    1985-SR-VI.5.3.3-3]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: dde-picture-on-a-renames-entry-ok
      *> source-format: fixed
      *>---
      *> §2023:13.16.3 SR8: the PICTURE clause shall not be specified for the
      *> subject of a RENAMES clause. The format of a level 66 entry forbids it
      *> too, which no program avoids.
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DDEPICRN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           05  A PIC X.
           05  B PIC X.
<<     66  N RENAMES A THRU B PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK"
           STOP RUN.
