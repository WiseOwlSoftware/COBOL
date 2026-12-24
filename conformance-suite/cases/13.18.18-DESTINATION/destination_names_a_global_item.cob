      *>--- conformance-case
      *> id: destination_names_a_global_item
      *> rules: [SR-13.18.18.3-3, 2014-SR-13.18.18.2-3,
      *>    2002-SR-13.16.17.2-3]
      *> accept: [2002, 2014]
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2023:13.18.18.3 SR3: "If the subject of the entry is a global
      *> name, every data-name appearing in identifier-1 shall be a
      *> global name."
      *> The control of pb5577-destination-global-subject: the same
      *> program with the violation removed (the data item of
      *> identifier-1 is global).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5C169.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G-REC IS GLOBAL.
          05 G-A      PIC X DESTINATION L-A.
       01 L-A         PIC X IS GLOBAL.
       PROCEDURE DIVISION.
           DISPLAY "RAN"
           STOP RUN.
