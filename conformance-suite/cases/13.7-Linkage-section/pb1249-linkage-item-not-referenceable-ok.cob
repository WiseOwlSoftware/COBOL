      *>--- conformance-case
      *> id: pb1249-linkage-item-not-referenceable-ok
      *> rules: [SR-13.7.3-4, 2014-SR-13.7.2-4, 2002-SR-13.6.2-4,
      *>    1985-GR-X.5.1-4]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      * The control of pb1249-linkage-item-not-referenceable: the same
      * program without the violation, accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1249N1K.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A       PIC 9(4) VALUE 7.
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "PB1249N1CK" USING A.
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1249N1CK.
       DATA DIVISION.
       LINKAGE SECTION.
       01  L-A     PIC 9(4).
       01  L-Z     PIC 9(4).
       PROCEDURE DIVISION USING L-A.
       SUB-P.
           MOVE 5 TO L-A.
           DISPLAY "DONE".
           EXIT PROGRAM.
       END PROGRAM PB1249N1CK.
       END PROGRAM PB1249N1K.
