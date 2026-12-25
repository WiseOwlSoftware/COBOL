      *>--- conformance-case
      *> id: strong14-pd-by-value-legal
      *> rules: [SR-14.2.2-2, 2014-SR-14.2.2-2, 2002-SR-14.1.2-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:14.2.2 SR2: "Each data-name-1 specified in a BY VALUE
      *> phrase shall be defined as a data item of class numeric,
      *> message-tag, object, or pointer." (§2014:14.2.2 SR2 and
      *> §2002:14.1.2 SR2 name numeric, object and pointer.) The BY
      *> VALUE data-name VN is of class numeric. The program that has
      *> the header is not called, so only the header is judged. The
      *> control of the flagged tests. Fails if a numeric BY VALUE
      *> data-name is refused.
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
<<     PROCEDURE DIVISION USING BY VALUE VN.
           GOBACK.
       END PROGRAM S14BVS.
