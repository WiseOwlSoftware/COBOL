      *>--- conformance-case
      *> id: set-program-pointer-second-receiver-numeric
      *> rules: [SR-14.9.39.3-21, 2014-SR-14.9.35.2-21,
      *>    2002-SR-14.8.35.2-20]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: pb449-set-mixed-program-pointer-receivers-control
      *> source-format: fixed
      *>---
      *> §2023:14.9.39.3 SR21 (§2014:14.9.35.2 SR21, §2002:14.8.35.2
      *> SR20): "Identifier-7 shall reference a data item of category
      *> program-pointer." PP1, the first receiver of the marked
      *> statement, is a program-pointer, and WS-N, the second one, is
      *> numeric. Fails if the first receiver alone is checked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETPP2N.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PP1 USAGE PROGRAM-POINTER.
       01 PP2 USAGE PROGRAM-POINTER.
       01 PP3 USAGE PROGRAM-POINTER.
       01 WS-N PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-P.
<<         SET PP1 WS-N TO PP2
           DISPLAY "DONE"
           STOP RUN.
