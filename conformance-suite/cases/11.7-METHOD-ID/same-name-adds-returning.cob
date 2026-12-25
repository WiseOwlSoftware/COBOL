      *>--- conformance-case
      *> id: same-name-adds-returning
      *> rules: [SR-11.7.3-9, 2014-SR-11.7.2-9]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: g2002-override-adds-returning-control
      *> source-format: fixed
      *>---
      *> §2023:11.7.3 SR9 (§2014:11.7.2 SR9): "If method-name-1 or
      *> literal-1 is the same as a method-name inherited or implemented
      *> by the containing definition, the parameter declarations,
      *> returning item, and exceptions that may be raised on the
      *> procedure division header shall obey the rules of conformance".
      *> The method PUTV of the subclass returns an item, and the
      *> inherited PUTV returns none. The returning item belongs to the
      *> method resolution signature (§2023:9.3.5.3 item 6), so the two
      *> signatures differ: PUTV overrides nothing, needs no OVERRIDE
      *> phrase, and breaks no other rule. (At 2002 a method of an
      *> inherited name needs the phrase, §2002:11.6.2 SR4.)
      *> Fails if the returning items are not compared.
       IDENTIFICATION DIVISION.
       CLASS-ID. OVRNSB INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. PUTV.
       DATA DIVISION.
       LINKAGE SECTION.
       01 V PIC 9(4).
       PROCEDURE DIVISION USING V.
           DISPLAY "BASE".
       END METHOD PUTV.
       END OBJECT.
       END CLASS OVRNSB.
       IDENTIFICATION DIVISION.
       CLASS-ID. OVRNSC INHERITS FROM OVRNSB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS OVRNSB.
       OBJECT.
       PROCEDURE DIVISION.
<<     METHOD-ID. PUTV.
       DATA DIVISION.
       LINKAGE SECTION.
       01 V PIC 9(4).
       01 W PIC 9(4).
       PROCEDURE DIVISION USING V RETURNING W.
           DISPLAY "SUB".
       END METHOD PUTV.
       END OBJECT.
       END CLASS OVRNSC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OVRNSM.
       PROCEDURE DIVISION.
           STOP RUN.
       END PROGRAM OVRNSM.
