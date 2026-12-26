      *>--- conformance-case
      *> id: exit-raising-ecuser-of-the-containing-program-control
      *> rules: [2002-SR-14.8.13.2-3, 2014-SR-14.9.13.2-3,
      *>    SR-14.9.14.3-3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of exit-raising-ecuser-of-the-containing-program:
      *> the header of the contained program lists the name too.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M1031XRC.
       PROCEDURE DIVISION RAISING EC-USER-M1031.
       MAIN-P.
           CALL "M1031XRCS" AS NESTED
           DISPLAY "OK"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M1031XRCS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X VALUE "N".
       PROCEDURE DIVISION RAISING EC-USER-M1031.
       P1.
           IF W = "Y"
               EXIT PROGRAM
                   RAISING EXCEPTION
<<                 EC-USER-M1031
           END-IF
           DISPLAY "CALLED".
       END PROGRAM M1031XRCS.
       END PROGRAM M1031XRC.
