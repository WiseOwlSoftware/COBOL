*>--- conformance-case
*> id: pb133-arg-conformance-ok
*> rules: [SR-13.7.3-3, GR-14.8.2.3.2-L2.2, SR-14.9.4.3-25,
*>    GR-14.8.1-p1, 2014-SR-13.7.2-3, 2002-SR-13.6.2-3]
*> accept: {from: 2002}
*> source-format: free
*>---
      *> The control of pb133-arg-conformance: the same program without the
      *> violation, accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OM1K.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-A PIC 9(4) VALUE 5.
       PROCEDURE DIVISION.
       MAIN.
           CALL "S1K" AS NESTED USING W-A OMITTED
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S1K.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-A PIC 9(4).
       01 L-B PIC 9(4).
       01 L-C PIC 9(4).
       PROCEDURE DIVISION USING L-A OPTIONAL L-B OPTIONAL L-C.
       P.
           IF L-B IS OMITTED DISPLAY "B-OMITTED" END-IF
           IF L-C IS OMITTED DISPLAY "C-OMITTED" END-IF
           IF L-A IS NOT OMITTED DISPLAY "A-PRESENT" END-IF
           GOBACK.
       END PROGRAM S1K.
       END PROGRAM OM1K.
