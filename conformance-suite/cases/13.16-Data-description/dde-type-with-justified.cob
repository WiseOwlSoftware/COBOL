      *>--- conformance-case
      *> id: dde-type-with-justified
      *> rules: [2002-SR-13.14.2-13, 2014-SR-13.16.2-14, SR-13.16.3-14]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: dde-type-with-justified-ok
      *> source-format: fixed
      *>---
      *> §2023:13.16.3 SR14 (§2002:13.14.2 SR13): the TYPE clause shall not
      *> be specified in the same entry with any clause outside the listed
      *> ones; JUSTIFIED is not listed. Fails if the line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DDETYJ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T TYPEDEF PIC X(4).
<<     01  A TYPE T JUSTIFIED RIGHT.
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
