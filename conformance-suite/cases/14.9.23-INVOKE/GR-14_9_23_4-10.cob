      *>--- conformance-case
      *> id: GR-14_9_23_4-10
      *> rules: [GR-14.9.23.4-10, 2014-GR-14.9.22.3-10, 2014-SR-14.9.22.2-9, SR-14.9.23.3-9,
      *>    GR-14.6.13.1.6-T13.80, 2014-GR-14.6.12.1.5-T14.55]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:14.9.23.4 GR10 (INVOKE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the WEAK drafts
      *> (checked against the 2023 text, §2023:8.8.4.8.4 GR1c) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-OO-ARG-OMITTED CHECKING ON
       IDENTIFICATION DIVISION.
       CLASS-ID. OMCLS.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. CHK.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P PIC X(4).
       PROCEDURE DIVISION USING BY REFERENCE OPTIONAL P.
           IF P IS OMITTED
               DISPLAY "OMITTED"
           ELSE
               DISPLAY "GOT " P
           END-IF
           INVOKE SELF "INNER" USING BY REFERENCE P
           GOBACK.
       END METHOD CHK.
       IDENTIFICATION DIVISION.
       METHOD-ID. INNER.
       DATA DIVISION.
       LINKAGE SECTION.
       01 Q PIC X(4).
       PROCEDURE DIVISION USING BY REFERENCE OPTIONAL Q.
           IF Q IS NOT OMITTED
               DISPLAY "INNER " Q
           ELSE
               DISPLAY "INNER OMITTED"
           END-IF
           GOBACK.
       END METHOD INNER.
       END FACTORY.
       END CLASS OMCLS.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS OMCLS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(4) VALUE "ABCD".
       PROCEDURE DIVISION.
           INVOKE OMCLS "CHK" USING OMITTED
           INVOKE OMCLS "CHK" USING BY REFERENCE W
           DISPLAY "DONE"
           STOP RUN.
       END PROGRAM MAINP.
