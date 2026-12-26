      *>--- conformance-case
      *> id: goback-raising-ecuser-of-the-containing-program
      *> rules: [2014-SR-14.9.17.2-2, SR-14.9.18.3-2]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: goback-raising-ecuser-of-the-containing-program-control
      *> source-format: fixed
      *>---
      *> §2023:14.9.18.3 SR2 (§2014:14.9.17.2 SR2): "If
      *> exception-name-1 is a level-3 exception-name for EC-USER,
      *> exception-name-1 shall be specified in the RAISING phrase of
      *> the procedure division header of the source element in which
      *> this GOBACK statement is contained." (The 2014 text prints
      *> "this EXIT statement" there, of the GOBACK statement.) The
      *> header of the containing program lists EC-USER-D3P7; the
      *> contained program, which has the GOBACK statement, does not
      *> list it. Fails if the name is looked for in every header of
      *> the compilation group, or in that of the containing program.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D3P7GB.
       PROCEDURE DIVISION RAISING EC-USER-D3P7.
       MAIN-P.
           CALL "D3P7GBS" AS NESTED
           DISPLAY "OK"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D3P7GBS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X VALUE "N".
       PROCEDURE DIVISION.
       P1.
           IF W = "Y"
<<             GOBACK RAISING EXCEPTION EC-USER-D3P7
           END-IF
           DISPLAY "CALLED".
       END PROGRAM D3P7GBS.
       END PROGRAM D3P7GB.
