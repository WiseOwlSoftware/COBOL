      *>--- conformance-case
      *> id: pb5577-destination-global-subject
      *> rules: [SR-13.18.18.3-3, 2014-SR-13.18.18.2-3,
      *>    2002-SR-13.16.17.2-3]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: destination_names_a_global_item
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> ISO §2023:13.18.18.3 SR3 (ISO/IEC 1989:2002 §13.16.17.2 SR3): "If
      *> the subject of the entry is a global name, every data-name
      *> appearing in identifier-1 shall be a global name." G-A is global
      *> (its record is) and names L-A, which is not: COBOL9097
      *> (kb/Work PB5577).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5577DG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G-REC IS GLOBAL.
          05 G-A      PIC X DESTINATION
<<            L-A.
       01 L-A         PIC X.
       PROCEDURE DIVISION.
           DISPLAY "RAN"
           STOP RUN.
