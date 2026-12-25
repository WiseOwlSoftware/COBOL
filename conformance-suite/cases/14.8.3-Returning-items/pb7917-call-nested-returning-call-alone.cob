      *>--- conformance-case
      *> id: pb7917-call-nested-returning-call-alone
      *> rules: [SR-14.8.3.1-p1, 2014-SR-14.8.2-p1,
      *>    2002-SR-14.7.2-p1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: strong14-returning-call-legal
      *> source-format: fixed
      *>---
      *> §2023:14.8.3.1: "A returning item shall be specified in the
      *> activating statement if and only if a returning item is
      *> specified in the procedure division header of the activated
      *> element. A returning item is implicitly specified in the
      *> activating element when a function or inline method invocation
      *> is referenced." (The 2014 and 2002 texts are the same.) The
      *> CALL statement AS NESTED has a returning item and the header
      *> of the contained program has none. Fails if the marked line is
      *> accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14RPR IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 PR PIC 9(3).
       PROCEDURE DIVISION RETURNING PR.
       END PROGRAM S14RPR.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14RPN IS PROTOTYPE.
       PROCEDURE DIVISION.
       END PROGRAM S14RPN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14RCM.
       PROCEDURE DIVISION.
           DISPLAY "RETURNING CALL"
           GOBACK.
       END PROGRAM S14RCM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14RCC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM S14RPR
           PROGRAM S14RPN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC 9(3).
       PROCEDURE DIVISION.
       P1.
           CALL S14RPR RETURNING R.
           CALL S14RPN.
           CALL "S14RNR" AS NESTED RETURNING R.
<<         CALL "S14RNN" AS NESTED RETURNING R.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14RNR.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC 9(3).
       PROCEDURE DIVISION RETURNING L.
       P2.
           MOVE 1 TO L
           GOBACK.
       END PROGRAM S14RNR.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14RNN.
       PROCEDURE DIVISION.
       P3.
           GOBACK.
       END PROGRAM S14RNN.
       END PROGRAM S14RCC.
