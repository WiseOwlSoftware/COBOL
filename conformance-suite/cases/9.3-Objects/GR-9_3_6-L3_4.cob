      *>--- conformance-case
      *> id: GR-9_3_6-L3_4
      *> rules: [GR-9.3.6-L3.4]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:9.3.6 GRL3.4 (Objects). An output test: the program must
      *> translate and run at 2023 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by the 2023 hand audit of the WEAK drafts (checked
      *> against the 2023 text, §2023:14.2.3 GR9) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. Acc.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. Show AS "Show".
       DATA DIVISION.
       LINKAGE SECTION.
       01 P PIC X(5).
       PROCEDURE DIVISION USING BY REFERENCE P.
           DISPLAY "[" P "]"
           MOVE "ZZZZZ" TO P
           GOBACK.
       END METHOD Show.
       END FACTORY.
       END CLASS Acc.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. Main.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Acc.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(5) VALUE "ABCDE".
       PROCEDURE DIVISION.
           INVOKE Acc "Show" USING BY CONTENT W
           DISPLAY W
           INVOKE Acc "Show" USING BY CONTENT "VWXYZ"
           STOP RUN.
       END PROGRAM Main.
