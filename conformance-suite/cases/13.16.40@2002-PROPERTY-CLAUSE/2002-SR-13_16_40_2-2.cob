      *>--- conformance-case
      *> id: 2002-SR-13_16_40_2-2
      *> rules: [SR-13.18.42.3-2, 2002-SR-13.16.40.2-2,
      *>    2014-SR-13.18.42.2-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:13.16.40.2 SR2 (PROPERTY clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> PROPERTY on a non-OCCURS elementary item yields implicit
      *> GET/SET methods (GR1, GR2), but DISPLAY W shows an unedited
      *> numeric item, which breaks the portability rules; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> §2023:13.18.42.3 SR2: CNT is subject to no OCCURS clause, so
      *> PROPERTY is allowed. Fails if it is refused or the property
      *> does not give and take the value.
       IDENTIFICATION DIVISION.
       CLASS-ID. PCLS INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CNT PIC 9(3) VALUE 7 PROPERTY.
       END OBJECT.
       END CLASS PCLS.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PCLS
           PROPERTY CNT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OBJ USAGE OBJECT REFERENCE PCLS.
       01 W PIC ZZ9.
       PROCEDURE DIVISION.
           INVOKE PCLS "New" RETURNING OBJ
           MOVE CNT OF OBJ TO W
           DISPLAY W
           MOVE 42 TO CNT OF OBJ
           MOVE CNT OF OBJ TO W
           DISPLAY W
           STOP RUN.
       END PROGRAM MAINP.
