      *>--- conformance-case
      *> id: exit-raising-ecuser-of-the-containing-program
      *> rules: [2002-SR-14.8.13.2-3, 2014-SR-14.9.13.2-3,
      *>    SR-14.9.14.3-3]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: exit-raising-ecuser-of-the-containing-program-control
      *> source-format: fixed
      *>---
      *> §2023:14.9.14.3 SR3 (§2014:14.9.13.2 SR3, §2002:14.8.13.2 SR3):
      *> an exception-name for EC-USER "shall be specified in the
      *> RAISING phrase of the procedure division header of the source
      *> element in which this EXIT statement is contained".
      *> The header of the containing program lists EC-USER-M1031; the
      *> contained program, which has the EXIT statement, does not list
      *> it. The marked line holds the operand alone: the archaic EXIT
      *> PROGRAM of 2023 stands on another line.
      *> Fails if the name is looked for in every header of the
      *> compilation group, or in that of the containing program.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M1031XR.
       PROCEDURE DIVISION RAISING EC-USER-M1031.
       MAIN-P.
           CALL "M1031XRS" AS NESTED
           DISPLAY "OK"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M1031XRS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X VALUE "N".
       PROCEDURE DIVISION.
       P1.
           IF W = "Y"
               EXIT PROGRAM
                   RAISING EXCEPTION
<<                 EC-USER-M1031
           END-IF
           DISPLAY "CALLED".
       END PROGRAM M1031XRS.
       END PROGRAM M1031XR.
