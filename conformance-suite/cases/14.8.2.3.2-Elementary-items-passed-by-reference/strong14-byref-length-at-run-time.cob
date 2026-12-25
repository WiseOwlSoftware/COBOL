      *>--- conformance-case
      *> id: strong14-byref-length-at-run-time
      *> rules: [2002-SR-14.7.1.2.1-L2.1, 2014-SR-14.8.1.2.1-L2.1,
      *>    GR-14.8.2.3.2-L2.1, 2014-GR-14.6.12.1.5-T14.71,
      *>    2002-GR-14.5.12.1.5-T14.60]
      *> accept: {from: 2002}
      *> requires: [A.3-46]
      *> source-format: fixed
      *>---
      *> §2002:14.7.1.2.1 (§2014:14.8.1.2.1 and §2023:14.8.2.3.2
      *> likewise): "If the activated element is a program for which
      *> there is no program-specifier in the REPOSITORY paragraph of
      *> the activating element and there is no NESTED phrase specified
      *> on the CALL statement, the formal parameter shall be of the
      *> same length as the corresponding argument." A violation is
      *> found when the CALL runs and raises EC-PROGRAM-ARG-MISMATCH
      *> (§2023:14.9.4.4 GR3d): the program is not called and the ON
      *> EXCEPTION phrase runs. The formal parameter has 6 positions,
      *> and the arguments have 4, 6 and 8. Fails if a longer or a
      *> shorter formal parameter is not detected, or an equal one is.
       >>TURN EC-PROGRAM-ARG-MISMATCH CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14LNM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A4 PIC X(4) VALUE "ABCD".
       01 A6 PIC X(6) VALUE "EFGHIJ".
       01 A8 PIC X(8) VALUE "KLMNOPQR".
       PROCEDURE DIVISION.
       P1.
           CALL "S14LNS" USING A4
               ON EXCEPTION
                   DISPLAY "A4 " FUNCTION EXCEPTION-STATUS (1:23)
               NOT ON EXCEPTION DISPLAY "A4 CALLED"
           END-CALL
           CALL "S14LNS" USING A6
               ON EXCEPTION
                   DISPLAY "A6 " FUNCTION EXCEPTION-STATUS (1:23)
               NOT ON EXCEPTION DISPLAY "A6 CALLED"
           END-CALL
           CALL "S14LNS" USING A8
               ON EXCEPTION
                   DISPLAY "A8 " FUNCTION EXCEPTION-STATUS (1:23)
               NOT ON EXCEPTION DISPLAY "A8 CALLED"
           END-CALL
           GOBACK.
       END PROGRAM S14LNM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14LNS.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P PIC X(6).
       PROCEDURE DIVISION USING BY REFERENCE P.
       P2.
           DISPLAY "IN " P
           GOBACK.
       END PROGRAM S14LNS.
