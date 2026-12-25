      *>--- conformance-case
      *> id: pb5577-destination-global-subscript
      *> rules: [SR-13.18.18.3-3, 2014-SR-13.18.18.2-3,
      *>    2002-SR-13.16.17.2-3]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: destination_subscript_is_global
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> ISO §2023:13.18.18.3 SR3 (ISO/IEC 1989:2002 §13.16.17.2 SR3): "If
      *> the subject of the entry is a global name, every data-name
      *> appearing in identifier-1 shall be a global name." G-A is global
      *> and its identifier-1 G-OUT(L-IX) is subscripted by L-IX, which is
      *> not: COBOL9097 (kb/Work PB5577 review R1-3).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5577GS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G-REC IS GLOBAL.
          05 G-A      PIC 9 DESTINATION
<<            G-OUT(L-IX).
       01 G-T IS GLOBAL.
          05 G-OUT    PIC 9 OCCURS 3.
       01 L-IX        PIC 9 VALUE 2.
       PROCEDURE DIVISION.
           DISPLAY "RAN"
           STOP RUN.
