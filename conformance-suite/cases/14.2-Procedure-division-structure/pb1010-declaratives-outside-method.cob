      *>--- conformance-case
      *> id: pb1010-declaratives-outside-method
      *> rules: [SR-14.2.2-10, 2014-SR-14.2.2-10, 2002-SR-14.1.2-10]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: pb1010-declaratives-outside-method-control
      *> source-format: fixed
      *>---
      *> kb/Work PB1010. §2023:14.2.2 SR10 (§2014:14.2.2 and
      *> §2002:14.1.2 likewise): "Formats 1 and 2 may be specified in a
      *> source element if and only if that source element is" a
      *> function, method or program definition or a prototype of a
      *> function or a program. The marked line begins declaratives in
      *> the procedure division of the instance definition, outside its
      *> method. Fails if only loose statements are refused there.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1010NM.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE"
           STOP RUN.
       END PROGRAM PB1010NM.
       IDENTIFICATION DIVISION.
       CLASS-ID. PB1010NO.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
<<     DECLARATIVES.
       D0 SECTION.
           USE AFTER EXCEPTION CONDITION EC-ALL.
       END DECLARATIVES.
       IDENTIFICATION DIVISION.
       METHOD-ID. M1.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-ALL.
       END DECLARATIVES.
       S1 SECTION.
       P1.
           CONTINUE.
       END METHOD M1.
       END OBJECT.
       END CLASS PB1010NO.
