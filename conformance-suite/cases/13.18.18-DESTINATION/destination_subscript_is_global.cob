      *>--- conformance-case
      *> id: destination_subscript_is_global
      *> rules: [SR-13.18.18.3-3, 2014-SR-13.18.18.2-3,
      *>    2002-SR-13.16.17.2-3]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2023:13.18.18.3 SR3: "If the subject of the entry is a global
      *> name, every data-name appearing in identifier-1 shall be a
      *> global name."
      *> The control of pb5577-destination-global-subscript: the same
      *> program with the violation removed (the subscript of
      *> identifier-1 is global).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5C170.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G-REC IS GLOBAL.
<<        05 G-A      PIC 9 DESTINATION G-OUT(L-IX).
       01 G-T IS GLOBAL.
          05 G-OUT    PIC 9 OCCURS 3.
       01 L-IX        PIC 9 VALUE 2 IS GLOBAL.
       PROCEDURE DIVISION.
           DISPLAY "RAN"
           STOP RUN.
