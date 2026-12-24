      *>--- conformance-case
      *> id: GR-12_3_8_4-5
      *> rules: [GR-12.3.8.4-5, GR-9.3.8.2.4-p1]
      *> accept: {from: 2023}
      *> requires: [A.4.10]
      *> source-format: fixed
      *>---
      *> §2023:12.3.8.4 GR5 (REPOSITORY paragraph). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. Apple.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. Name.
       DATA DIVISION.
       LINKAGE SECTION.
       01 RES PIC X(5).
       PROCEDURE DIVISION RETURNING RES.
           MOVE "APPLE" TO RES
           GOBACK.
       END METHOD Name.
       END FACTORY.
       END CLASS Apple.
       IDENTIFICATION DIVISION.
       CLASS-ID. Pear.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. Name.
       DATA DIVISION.
       LINKAGE SECTION.
       01 RES PIC X(5).
       PROCEDURE DIVISION RETURNING RES.
           MOVE "PEAR" TO RES
           GOBACK.
       END METHOD Name.
       END FACTORY.
       END CLASS Pear.
       IDENTIFICATION DIVISION.
       CLASS-ID. Holder USING T.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS T.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. Show.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 W PIC X(5).
       PROCEDURE DIVISION.
           INVOKE T "Name" RETURNING W
           DISPLAY W
           GOBACK.
       END METHOD Show.
       END FACTORY.
       END CLASS Holder.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Apple
           CLASS Pear
           CLASS Holder
           CLASS HolderA EXPANDS Holder USING Apple
           CLASS HolderP EXPANDS Holder USING Pear.
       PROCEDURE DIVISION.
           INVOKE HolderA "Show"
           INVOKE HolderP "Show"
           STOP RUN.
       END PROGRAM MAINPROG.
