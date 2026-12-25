      *>--- conformance-case
      *> id: r85-renames-qualified-by-fd-sd-and-cd
      *> rules: [1985-SR-VI.5.11.3-3]
      *> accept: [85]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §1985:VI.5.11.3 SR3: "Data-name-1 cannot be used as a
      *> qualifier, and can only be qualified by the names of the
      *> associated level 01, FD, CD, or SD entries."
      *> Four RENAMES entries have the name RX: of a record of the FD
      *> entry F1, of the SD entry S1, of the CD entry CD-IN and of
      *> working storage. Each is referenced by the name of its entry,
      *> the last by its level 01, and shows the characters of its own
      *> record. A compiler that refuses a qualifier, or finds another
      *> RX, gives other lines.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P85RNQU.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "p85rnqu.dat".
           SELECT S1 ASSIGN TO "p85rnqu.tmp".
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  F-REC.
           05  FA PIC X(2).
           05  FB PIC X(3).
       66  RX RENAMES FA THRU FB.
       SD  S1.
       01  S-REC.
           05  SA PIC X(4).
           05  SB PIC X(3).
       66  RX RENAMES SA THRU SB.
       WORKING-STORAGE SECTION.
       01  W-REC.
           05  WA PIC X(3) VALUE "WWW".
       66  RX RENAMES WA.
       COMMUNICATION SECTION.
       CD  CD-IN FOR INPUT
           SYMBOLIC QUEUE IS SQ
           MESSAGE COUNT IS MC.
       01  C-REC.
           05  CA PIC X(3).
           05  CB PIC X(3).
           05  FILLER PIC X(81).
       66  RX RENAMES CA THRU CB.
       PROCEDURE DIVISION.
       MAIN-S SECTION.
       P1.
           OPEN OUTPUT F1.
           MOVE "AB" TO FA.
           MOVE "CDE" TO FB.
           DISPLAY "FD " RX OF F1.
           WRITE F-REC.
           CLOSE F1.
           MOVE "KLM" TO CA.
           MOVE "NOP" TO CB.
           DISPLAY "CD " RX OF CD-IN.
           DISPLAY "01 " RX OF W-REC.
           SORT S1 ON ASCENDING KEY SA
               INPUT PROCEDURE IS RELEASE-S
               OUTPUT PROCEDURE IS RETURN-S.
           STOP RUN.
       RELEASE-S SECTION.
       R1.
           MOVE "FGHI" TO SA.
           MOVE "JQR" TO SB.
           DISPLAY "SD " RX OF S1.
           RELEASE S-REC.
       RETURN-S SECTION.
       R2.
           RETURN S1 AT END DISPLAY "AT END".
           DISPLAY "SD " RX OF S1.
