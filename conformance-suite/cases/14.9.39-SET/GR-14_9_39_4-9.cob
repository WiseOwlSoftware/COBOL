      *>--- conformance-case
      *> id: GR-14_9_39_4-9
      *> rules: [GR-14.9.39.4-9, 2014-GR-14.9.35.3-9, FMT-14.9.39.2]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:14.9.39.4 GR9 (SET statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. Cls INHERITS FROM Base.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Base.
       END CLASS Cls.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETOBJ.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Cls.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O1 USAGE OBJECT REFERENCE Cls.
       01 O2 USAGE OBJECT REFERENCE Cls.
       01 R1 USAGE OBJECT REFERENCE Cls.
       01 R2 USAGE OBJECT REFERENCE Cls.
       PROCEDURE DIVISION.
           INVOKE Cls "New" RETURNING O1
           INVOKE Cls "New" RETURNING O2
           SET R1 R2 TO O2
           SET R1 R2 TO O1
           IF R1 = O1
               DISPLAY "R1 IS O1"
           ELSE
               DISPLAY "R1 NOT O1"
           END-IF
           IF R2 = O1
               DISPLAY "R2 IS O1"
           ELSE
               DISPLAY "R2 NOT O1"
           END-IF
           IF R2 = O2
               DISPLAY "R2 IS O2"
           ELSE
               DISPLAY "R2 NOT O2"
           END-IF
           STOP RUN.
       END PROGRAM SETOBJ.
