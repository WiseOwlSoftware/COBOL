      *>--- conformance-case
      *> id: GR-9_3_8_2_3-2
      *> rules: [GR-9.3.8.2.3-2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:9.3.8.2.3 GR2 (Conformance for object orientation). An
      *> output test: the program must translate and run at 2023 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the 2023 hand audit of
      *> the API drafts (corrected against the 2023 text,
      *> §2023:9.3.8.2.3 GR2a) by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       INTERFACE-ID. IFACE2.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SHOW.
       DATA DIVISION.
       LINKAGE SECTION.
       01 OBJ USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION USING OBJ.
       END METHOD SHOW.
       END INTERFACE IFACE2.
       IDENTIFICATION DIVISION.
       CLASS-ID. CLS1 INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE IFACE2.
       IDENTIFICATION DIVISION.
       OBJECT.
           IMPLEMENTS IFACE2.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SHOW.
       DATA DIVISION.
       LINKAGE SECTION.
       01 OBJ USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION USING OBJ.
           IF OBJ = NULL
               DISPLAY "NULL"
           ELSE
               DISPLAY "OBJ"
           END-IF
           GOBACK.
       END METHOD SHOW.
       END OBJECT.
       END CLASS CLS1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CLS1
           INTERFACE IFACE2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R USAGE OBJECT REFERENCE IFACE2.
       01 U USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION.
           INVOKE CLS1 "NEW" RETURNING R
           SET U TO NULL
           INVOKE R "SHOW" USING U
           SET U TO R
           INVOKE R "SHOW" USING U
           STOP RUN.
       END PROGRAM MAINP.
