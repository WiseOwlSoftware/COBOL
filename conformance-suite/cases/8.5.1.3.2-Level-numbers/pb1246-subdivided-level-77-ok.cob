*>--- conformance-case
*> id: pb1246-subdivided-level-77-ok
*> rules: [GR-8.5.1.3.2-3, GR-8.5.1.3.2-p5, 2014-GR-13.18.33.3-2,
*>    2014-GR-8.5.1.2.1-p5, 2002-GR-8.5.1.2.1-p5]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of pb1246-subdivided-level-77: Y is an item of its
*> own with the level-number 77.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1246SUBDIV77C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       77  X PIC X VALUE "X".
       77  Y PIC X VALUE "Y".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY X Y.
           STOP RUN.
