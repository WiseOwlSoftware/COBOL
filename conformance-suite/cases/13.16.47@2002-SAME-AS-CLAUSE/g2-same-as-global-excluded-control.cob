      *>--- conformance-case
      *> id: g2-same-as-global-excluded-control
      *> rules: [2002-GR-13.16.47.3-1, 2014-GR-13.18.49.3-1,
      *>    GR-13.18.49.4-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of g2-same-as-global-excluded: the contained program
      *> refers to the global item GLB1 and not to S3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2SAX03.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  GLB1 PIC X(4) GLOBAL VALUE "GLOB".
       01  S3 SAME AS GLB1.
       PROCEDURE DIVISION.
           CALL "G2SAX3N"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2SAX3N.
       PROCEDURE DIVISION.
           DISPLAY GLB1
           GOBACK.
       END PROGRAM G2SAX3N.
       END PROGRAM G2SAX03.
