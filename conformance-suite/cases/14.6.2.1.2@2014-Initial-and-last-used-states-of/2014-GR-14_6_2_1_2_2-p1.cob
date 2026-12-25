      *>--- conformance-case
      *> id: 2014-GR-14_6_2_1_2_2-p1
      *> rules: [2014-GR-14.6.2.1.2.2-p1, 2002-GR-14.5.2.1.2.2-p1,
      *>    GR-14.6.2.3.3-p1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:14.6.2.1.2.2 (§2002:14.5.2.1.2.2 and §2023:14.6.2.3.3
      *> likewise): "External data is always in the last-used state
      *> except when the run unit is activated." XII is an initial
      *> program: its internal item Y has its initial value at each
      *> call, and the external item X the value that the last program
      *> left. Fails if the activation of an initial program puts its
      *> external records in the initial state too.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. XIM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X EXTERNAL.
       PROCEDURE DIVISION.
       M-P.
           MOVE "A" TO X
           CALL "XII"
           DISPLAY "M " X
           CALL "XII"
           DISPLAY "M " X
           STOP RUN.
       END PROGRAM XIM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. XII IS INITIAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X EXTERNAL.
       01 Y PIC X VALUE "Y".
       PROCEDURE DIVISION.
       M-P.
           DISPLAY "I " X " " Y
           IF X = "A" MOVE "B" TO X ELSE MOVE "C" TO X END-IF
           MOVE "Z" TO Y
           GOBACK.
       END PROGRAM XII.
