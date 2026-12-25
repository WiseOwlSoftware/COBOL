      *>--- conformance-case
      *> id: SR-11_7_3-8
      *> rules: [SR-11.7.3-8, 2014-SR-11.7.2-8, 2014-GR-8.3.1.1.1-p8,
      *>    2014-SR-8.3.1.1.1-p13, 2014-FMT-11.7.1, FMT-11.7.2,
      *>    SR-8.3.2.2-p13]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:11.7.3 SR8 (METHOD-ID paragraph). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. Fin-Class.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. Get-Val AS "GetVal" FINAL.
       DATA DIVISION.
       LINKAGE SECTION.
       01 RES PIC X(9).
       PROCEDURE DIVISION RETURNING RES.
           MOVE "FINAL-OK" TO RES
           GOBACK.
       END METHOD Get-Val.
       END FACTORY.
       END CLASS Fin-Class.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MainProg.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Fin-Class.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(9).
       PROCEDURE DIVISION.
           INVOKE Fin-Class "GetVal" RETURNING W
           DISPLAY W
           STOP RUN.
       END PROGRAM MainProg.
