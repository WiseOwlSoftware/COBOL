      *>--- conformance-case
      *> id: value_of_an_external_item_waits_for_initialize
      *> rules: [2002-GR-13.16.61.3-4, 2014-GR-13.18.63.3-4,
      *>    GR-13.18.63.4-4]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:13.16.61.3 GR4 (§2014:13.18.63.3 GR4, §2023:13.18.63.4
      *> GR4): VALUE clauses take effect "a) for external items, during
      *> the execution of an INITIALIZE statement", and "c) for all
      *> other items" also "when the object or runtime element is placed
      *> in initial state".
      *> Both programs describe the external record X. EXTVALB is an
      *> initial program: each activation places it in initial state,
      *> so its own item W is NEW1 at both calls, though it changes W
      *> to OLD1. X keeps WXYZ, which the calling program moved to it,
      *> through both activations. The INITIALIZE statement in the
      *> second call puts the VALUE into X, and the calling program
      *> reads it.
      *> Fails if the activation of a program that describes the record
      *> gives XF its VALUE: the called program then displays ABCD.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXTVALA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X EXTERNAL.
           05  XF PIC X(4) VALUE "ABCD".
       01  CALL-NO PIC X VALUE "1".
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "WXYZ" TO XF
           CALL "EXTVALB" USING CALL-NO
           DISPLAY "AFTER CALL 1 " XF
           MOVE "2" TO CALL-NO
           CALL "EXTVALB" USING CALL-NO
           DISPLAY "AFTER INITIALIZE " XF
           STOP RUN.
       END PROGRAM EXTVALA.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXTVALB IS INITIAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X EXTERNAL.
           05  XF PIC X(4) VALUE "ABCD".
       01  W PIC X(4) VALUE "NEW1".
       LINKAGE SECTION.
       01  L PIC X.
       PROCEDURE DIVISION USING L.
       SUB-P.
           DISPLAY "CALL " L " OWN " W " EXTERNAL " XF
           MOVE "OLD1" TO W
           IF L = "2"
               INITIALIZE X ALL TO VALUE
           END-IF
           GOBACK.
       END PROGRAM EXTVALB.
