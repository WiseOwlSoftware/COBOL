      *>--- conformance-case
      *> id: goback-raising-ecuser-of-the-containing-program-control
      *> rules: [2014-SR-14.9.17.2-2, SR-14.9.18.3-2]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> The control of
      *> goback-raising-ecuser-of-the-containing-program: the header of
      *> the contained program lists the name too.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D3P7GBC.
       PROCEDURE DIVISION RAISING EC-USER-D3P7.
       MAIN-P.
           CALL "D3P7GBSC" AS NESTED
           DISPLAY "OK"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D3P7GBSC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X VALUE "N".
       PROCEDURE DIVISION RAISING EC-USER-D3P7.
       P1.
           IF W = "Y"
               GOBACK RAISING EXCEPTION EC-USER-D3P7
           END-IF
           DISPLAY "CALLED".
       END PROGRAM D3P7GBSC.
       END PROGRAM D3P7GBC.
