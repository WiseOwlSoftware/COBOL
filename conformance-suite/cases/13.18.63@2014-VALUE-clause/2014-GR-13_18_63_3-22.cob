      *>--- conformance-case
      *> id: 2014-GR-13_18_63_3-22
      *> rules: [2014-GR-13.18.63.3-22]
      *> accept: [2014]
      *> requires: [2014-A.4.13]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.63.3 GR22 (VALUE clause). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r15 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> draft 2014-GR-13.18.63.3-22: a group conditional variable's
      *> content check runs although a subordinate item fails format
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G22.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  REC.
           05  G.
             88 GV VALUE "1AB" VALID.
             10 N PIC 9.
             10 X PIC XX.
       01  ST.
           05  SF PIC X VALIDATE-STATUS IS "E" WHEN ERROR ON FORMAT
               FOR N.
           05  SC PIC X VALIDATE-STATUS IS "E" WHEN ERROR ON CONTENT
               FOR G.
       PROCEDURE DIVISION.
           MOVE "1AB" TO REC MOVE "--" TO ST VALIDATE REC
           DISPLAY "1[" ST "]"
           MOVE "2AB" TO REC MOVE "--" TO ST VALIDATE REC
           DISPLAY "2[" ST "]"
           MOVE "ZAB" TO REC MOVE "--" TO ST VALIDATE REC
           DISPLAY "Z[" ST "]"
           STOP RUN.
       END PROGRAM G22.
