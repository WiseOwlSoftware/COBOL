      *>--- conformance-case
      *> id: 2014-FMT-12_4_4_1-4
      *> rules: [2014-FMT-12.4.4.1, 2014-FMT-12.4.4.9.1]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:12.4.4.1 (File control entry). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r3 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RFF4.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT S1 ASSIGN "rfs1"
               ORGANIZATION SEQUENTIAL.
           SELECT S2 ASSIGN USING NM SEQUENTIAL.
           SELECT OPTIONAL S3 ASSIGN TO "x" USING NM
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       SD S1.
       01 SR1 PIC X.
       SD S2.
       01 SR2 PIC X.
       SD S3.
       01 SR3 PIC X.
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       01 NM PIC X(12) VALUE "rfdyn.dat".
       PROCEDURE DIVISION.
       MAIN-P.
           SORT S1 ASCENDING KEY SR1
               INPUT PROCEDURE IN-1 OUTPUT PROCEDURE OUT-1
           SORT S2 ASCENDING KEY SR2
               INPUT PROCEDURE IN-2 OUTPUT PROCEDURE OUT-2
           SORT S3 ASCENDING KEY SR3
               INPUT PROCEDURE IN-3 OUTPUT PROCEDURE OUT-3
           STOP RUN.
       IN-1.
           MOVE "b" TO SR1
           RELEASE SR1
           MOVE "a" TO SR1
           RELEASE SR1.
       OUT-1.
           RETURN S1 AT END DISPLAY "END" END-RETURN
           DISPLAY SR1.
       IN-2.
           MOVE "b" TO SR2
           RELEASE SR2
           MOVE "a" TO SR2
           RELEASE SR2.
       OUT-2.
           RETURN S2 AT END DISPLAY "END" END-RETURN
           DISPLAY SR2.
       IN-3.
           MOVE "b" TO SR3
           RELEASE SR3
           MOVE "a" TO SR3
           RELEASE SR3.
       OUT-3.
           RETURN S3 AT END DISPLAY "END" END-RETURN
           DISPLAY SR3.
