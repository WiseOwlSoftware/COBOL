      *>--- conformance-case
      *> id: s14-call-omitted-not-optional
      *> rules: [2002-SR-14.8.4.2-21, 2014-SR-14.9.4.2-24,
      *>    SR-14.9.4.3-24, GR-14.2.3-3, 2014-GR-14.2.3-3,
      *>    2002-GR-14.1.3-3]
      *> flag: {kind: syntax, at: {from: 2002}, why: "The omitted argument and the header without OPTIONAL show in the source text."}
      *> control: s14-call-omitted-not-optional-ok
      *> source-format: fixed
      *>---
      *> §2023:14.9.4.3 SR24: OMITTED is written for a formal parameter
      *> with the OPTIONAL phrase only. L-B has none.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14OMIT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-A PIC 9(4) VALUE 5.
       PROCEDURE DIVISION.
       MAIN-P.
<<         CALL "S14OMITS" AS NESTED USING W-A OMITTED
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14OMITS.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-A PIC 9(4).
       01 L-B PIC 9(4).
       01 L-C PIC 9(4).
       PROCEDURE DIVISION USING L-A L-B OPTIONAL L-C.
       P1.
           IF L-C IS OMITTED DISPLAY "C-OMITTED" END-IF
           GOBACK.
       END PROGRAM S14OMITS.
       END PROGRAM S14OMIT.
