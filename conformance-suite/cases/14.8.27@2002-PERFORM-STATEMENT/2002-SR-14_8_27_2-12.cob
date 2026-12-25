      *>--- conformance-case
      *> id: 2002-SR-14_8_27_2-12
      *> rules: [2002-SR-14.8.27.2-12, 2014-SR-14.9.27.2-12,
      *>    SR-14.9.28.3-13]
      *> flag: {kind: syntax, at: {from: 2002}, why: "a procedure-name
      *>    that the program does not declare is found at compile time"}
      *> control: 2002-SR-14_8_27_2-12-control
      *> source-format: fixed
      *>---
      *> §2002:14.8.27.2 SR12, §2014:14.9.27.2 SR12, §2023:14.9.28.3
      *> SR13: "Procedure-name-2 shall be the name of either a
      *> paragraph or a section in the same source element as that in
      *> which the PERFORM statement is specified." OUTER-P is a
      *> paragraph of the containing program.
      *> Fails if a name not found in the contained program is looked
      *> for in the containing one, as a global name is.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTERP.
       PROCEDURE DIVISION.
       MAIN.
           CALL "INNERP".
           STOP RUN.
       OUTER-P.
           DISPLAY "OUTER".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNERP.
       PROCEDURE DIVISION.
       I-MAIN.
<<         PERFORM I-P1 THRU OUTER-P.
           EXIT PROGRAM.
       I-P1.
           DISPLAY "I-P1".
       I-P2.
           DISPLAY "I-P2".
       END PROGRAM INNERP.
       END PROGRAM OUTERP.
