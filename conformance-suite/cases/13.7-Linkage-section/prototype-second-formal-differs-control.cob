      *>--- conformance-case
      *> id: prototype-second-formal-differs-control
      *> rules: [SR-13.7.3-2, 2014-SR-13.7.2-2, 2002-SR-13.6.2-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of prototype-second-formal-differs: the same
      *> program with PIC 9(4) in both units.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PRSECFK IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01  L-A PIC X(3).
       01  L-B PIC 9(4).
       PROCEDURE DIVISION USING L-A L-B.
       END PROGRAM PRSECFK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PRSECFK.
       DATA DIVISION.
       LINKAGE SECTION.
       01  L-A PIC X(3).
       01  L-B PIC 9(4).
       PROCEDURE DIVISION USING L-A L-B.
       P-MAIN.
           GOBACK.
       END PROGRAM PRSECFK.
