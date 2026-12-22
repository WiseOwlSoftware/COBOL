      *>--- conformance-case
      *> id: GR-9_3_8_2_3-7
      *> rules: [GR-9.3.8.2.3-7, 2014-GR-9.3.8.1.2-7]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:9.3.8.2.3 GR7 (Conformance for object orientation). An
      *> output test: the program must translate and run at 2023 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the 2023 hand audit of
      *> the API drafts (corrected against the 2023 text,
      *> §2023:9.3.8.2.3 GR7) by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       INTERFACE-ID. IFACE.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. GETX.
       DATA DIVISION.
       LINKAGE SECTION.
       01 T-PAIR TYPEDEF STRONG.
          05 T-A PIC 9(3).
          05 T-B PIC 9(3).
       01 N TYPE T-PAIR.
       01 R PIC 9(3).
       PROCEDURE DIVISION USING N RETURNING R.
       END METHOD GETX.
       END INTERFACE IFACE.
       IDENTIFICATION DIVISION.
       CLASS-ID. CIMPL INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE IFACE.
       IDENTIFICATION DIVISION.
       OBJECT.
       IMPLEMENTS IFACE.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. GETX.
       DATA DIVISION.
       LINKAGE SECTION.
       01 T-PAIR TYPEDEF STRONG.
          05 T-A PIC 9(3).
          05 T-B PIC 9(3).
       01 N TYPE T-PAIR.
       01 R PIC 9(3).
       PROCEDURE DIVISION USING N RETURNING R.
           COMPUTE R = T-A OF N + T-B OF N
           GOBACK.
       END METHOD GETX.
       END OBJECT.
       END CLASS CIMPL.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CIMPL
           INTERFACE IFACE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T-PAIR TYPEDEF STRONG.
          05 T-A PIC 9(3).
          05 T-B PIC 9(3).
       01 OBJ USAGE OBJECT REFERENCE IFACE.
       01 A TYPE T-PAIR.
       01 B PIC 9(3).
       01  B-E PIC ZZ9.
       PROCEDURE DIVISION.
           MOVE 40 TO T-A OF A
           MOVE 2 TO T-B OF A
           INVOKE CIMPL "NEW" RETURNING OBJ
           INVOKE OBJ "GETX" USING A RETURNING B
           MOVE B TO B-E
           DISPLAY B-E
           STOP RUN.
       END PROGRAM MAINP.
