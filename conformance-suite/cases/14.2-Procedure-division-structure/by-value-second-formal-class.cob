      *>--- conformance-case
      *> id: by-value-second-formal-class
      *> rules: [SR-14.2.2-2, 2014-SR-14.2.2-2, 2002-SR-14.1.2-2]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: strong14-pd-by-value-legal
      *> source-format: fixed
      *>---
      *> §2023:14.2.2 SR2: "Each data-name-1 specified in a BY VALUE
      *> phrase shall be defined as a data item of class numeric,
      *> message-tag, object, or pointer." (§2014:14.2.2 and
      *> §2002:14.1.2 likewise.) The first data-name of the phrase, VN,
      *> is numeric; the second, VX, is of class alphanumeric. Fails if
      *> only the data-name directly after BY VALUE is checked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14BVM.
       PROCEDURE DIVISION.
           DISPLAY "BY VALUE"
           GOBACK.
       END PROGRAM S14BVM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14BVS.
       DATA DIVISION.
       LINKAGE SECTION.
       01 VN PIC 9(4).
       01 VX PIC X(4).
       01 VI USAGE INDEX.
<<     PROCEDURE DIVISION USING BY VALUE VN VX.
           GOBACK.
       END PROGRAM S14BVS.
