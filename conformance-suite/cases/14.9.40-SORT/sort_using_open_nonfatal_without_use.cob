      *>--- conformance-case
      *> id: sort_using_open_nonfatal_without_use
      *> rules: [GR-14.9.40.4-12, 2014-GR-14.9.36.3-12,
      *>    2002-GR-14.8.36.3-11]
      *> accept: {from: 2002}
      *> requires: [A.3-46, A.4.7, A.4.12]
      *> source-format: fixed
      *>---
      *> §2002:14.8.36.3 GR11 a) (§2014:14.9.36.3 GR12 a), and
      *> §2023:14.9.40.4 GR12 a)): when the implicit OPEN of a USING
      *> file has a nonfatal exception condition "or if there is no
      *> applicable USE procedure, the SORT statement continues as if
      *> the exception condition did not exist".
      *> H holds the physical file of G open for itself, so the OPEN of
      *> G has the status 61, EC-I-O-FILE-SHARING, a nonfatal
      *> condition. No USE procedure names G, an open mode or that
      *> exception. The SORT continues, and its READ of a file that is
      *> not open has the status 47. The procedure for
      *> EC-I-O-LOGIC-ERROR, whose checking is on, shows that status.
      *> Fails if the SORT ends after the OPEN: no line stands between
      *> SORT and AFTER.
       >>TURN EC-I-O-LOGIC-ERROR CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUSINFNU.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "susinfnw.tmp".
           SELECT H ASSIGN TO "susinfng.dat"
               SHARING WITH NO OTHER.
           SELECT G ASSIGN TO "susinfng.dat" FILE STATUS IS SG.
       DATA DIVISION.
       FILE SECTION.
       SD SW.
       01 SR PIC X(4).
       FD H.
       01 HR PIC X(4).
       FD G.
       01 GR PIC X(4).
       WORKING-STORAGE SECTION.
       01 SG PIC XX.
       01 E PIC X.
       PROCEDURE DIVISION.
       DECLARATIVES.
       UL SECTION.
           USE AFTER EXCEPTION CONDITION EC-I-O-LOGIC-ERROR.
       UL-P.
           DISPLAY "LOGIC ERROR " SG
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       M SECTION.
       M-P.
           OPEN OUTPUT H
           MOVE "HELD" TO HR
           WRITE HR
           CLOSE H
           OPEN INPUT H
           DISPLAY "SORT"
           SORT SW ON ASCENDING KEY SR
               USING G
               OUTPUT PROCEDURE IS SHOW
           DISPLAY "AFTER"
           CLOSE H
           STOP RUN.
       SHOW SECTION.
       SHOW-P.
           MOVE "N" TO E
           PERFORM UNTIL E = "Y"
               RETURN SW
                   AT END MOVE "Y" TO E
                   NOT AT END DISPLAY SR
               END-RETURN
           END-PERFORM.
