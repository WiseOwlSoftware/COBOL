      *>--- conformance-case
      *> id: GR-11_7_4-5
      *> rules: [GR-11.7.4-5, GR-14.6.2.4-p1, 2014-GR-11.7.3-5,
      *>    2014-GR-8.4.5-p1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:11.7.4 GR5 (METHOD-ID paragraph). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> Corrected by hand: "Within a class definition, the
      *> working-storage section may be specified only in a factory
      *> definition or an instance definition, but not in a method
      *> definition" (§2023:13.5.3 SR1): the method's own ITEM-X is
      *> declared in its LOCAL-STORAGE SECTION.
       IDENTIFICATION DIVISION.
       CLASS-ID. SHADOWC INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ITEM-X PIC X(6) VALUE "OBJECT".
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SHOWX.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 ITEM-X PIC X(6) VALUE "METHOD".
       PROCEDURE DIVISION.
           DISPLAY ITEM-X
           MOVE "LOCAL1" TO ITEM-X
           DISPLAY ITEM-X
           GOBACK.
       END METHOD SHOWX.
       IDENTIFICATION DIVISION.
       METHOD-ID. SHOWOBJ.
       PROCEDURE DIVISION.
           DISPLAY ITEM-X
           GOBACK.
       END METHOD SHOWOBJ.
       END OBJECT.
       END CLASS SHADOWC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS SHADOWC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OBJ USAGE OBJECT REFERENCE SHADOWC.
       PROCEDURE DIVISION.
           INVOKE SHADOWC "NEW" RETURNING OBJ
           INVOKE OBJ "SHOWX"
           INVOKE OBJ "SHOWOBJ"
           STOP RUN.
       END PROGRAM MAINP.
