      *>--- conformance-case
      *> id: g2-any-length-value-refused
      *> rules: [2002-SR-13.14.2-16]
      *> flag: {kind: syntax, at: [2002]}
      *> control: g2-any-length-value-refused-ok
      *> source-format: fixed
      *>---
      *> §2002:13.14.2 SR16: "If the ANY LENGTH clause is specified, the
      *> only other clauses permitted are level-number, entry-name,
      *> PICTURE, and USAGE." L1 also specifies VALUE, which COBOL-2002
      *> does not permit (2014 adds it, §2014:13.16.2 SR17; the accepted
      *> twin is pb5708-any-length-value-2014). A prohibiting syntax
      *> rule: the program shall be refused (COBOL5978). Before kb/Work
      *> PB5708 it compiled at 2002 and printed L1=XYZ.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2ALVR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WA PIC X(3) VALUE "XYZ".
       PROCEDURE DIVISION.
           CALL "G2ALVR2" USING WA
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2ALVR2.
       DATA DIVISION.
       LINKAGE SECTION.
<<     01 L1 PIC X ANY LENGTH VALUE "A".
       PROCEDURE DIVISION USING L1.
           DISPLAY "L1=" L1
           GOBACK.
       END PROGRAM G2ALVR2.
       END PROGRAM G2ALVR.
