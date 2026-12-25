      *>--- conformance-case
      *> id: dde-external-with-typedef
      *> rules: [2002-SR-13.14.2-5, 2014-SR-13.16.2-5]
      *> flag: {kind: syntax, at: [2002, 2014]}
      *> control: dde-external-with-typedef-ok
      *> source-format: fixed
      *>---
      *> §2002:13.14.2 SR5 (§2014:13.16.2 SR5): the EXTERNAL clause shall not
      *> be specified in the same entry as the TYPEDEF clause.
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DDEXTD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  T TYPEDEF EXTERNAL PIC X(4).
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
