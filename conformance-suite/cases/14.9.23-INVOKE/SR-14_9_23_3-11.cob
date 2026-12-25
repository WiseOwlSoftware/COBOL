      *>--- conformance-case
      *> id: SR-14_9_23_3-11
      *> rules: [SR-14.9.23.3-11, 2014-SR-14.9.22.2-11]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:14.9.23.3 SR11, §2014:14.9.22.2 SR11: "Identifier-4 shall
      *> reference a data item defined in the file, working-storage,
      *> local-storage, or linkage section."
      *> Twice returns the double of its argument. The returning item is,
      *> in this order, an item of the working-storage section (21: 42),
      *> of the local-storage section (50: 100), of the file section, the
      *> record of an open file (100: 200), and of the linkage section of
      *> a contained program (150: 300, seen in the argument of the
      *> CALL).
      *> Fails if a compiler refuses one of the sections or stores the
      *> result elsewhere.
       IDENTIFICATION DIVISION.
       CLASS-ID. Doubler.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. Twice AS "Twice".
       DATA DIVISION.
       LINKAGE SECTION.
       01 N PIC 9(4).
       01 R PIC 9(4).
       PROCEDURE DIVISION USING N RETURNING R.
           COMPUTE R = N * 2
           GOBACK.
       END METHOD Twice.
       END FACTORY.
       END CLASS Doubler.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Doubler.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "invret11.dat".
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 F-R PIC 9(4).
       WORKING-STORAGE SECTION.
       01 WS-N PIC 9(4) VALUE 21.
       01 WS-R PIC 9(4) VALUE 0.
       01  WS-R-E PIC ZZZ9.
       01  LS-R-E PIC ZZZ9.
       LOCAL-STORAGE SECTION.
       01 LS-N PIC 9(4) VALUE 50.
       01 LS-R PIC 9(4) VALUE 0.
       PROCEDURE DIVISION.
           INVOKE Doubler "Twice" USING WS-N RETURNING WS-R
           MOVE WS-R TO WS-R-E
           DISPLAY WS-R-E
           INVOKE Doubler "Twice" USING LS-N RETURNING LS-R
           MOVE LS-R TO LS-R-E
           DISPLAY LS-R-E
           OPEN OUTPUT F
           MOVE 0 TO F-R
           INVOKE Doubler "Twice" USING LS-R RETURNING F-R
           MOVE F-R TO LS-R-E
           DISPLAY LS-R-E
           CLOSE F
           CALL "INVLK11" USING LS-N
           MOVE LS-N TO LS-R-E
           DISPLAY LS-R-E
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INVLK11.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 V PIC 9(4) VALUE 150.
       LINKAGE SECTION.
       01 LK-R PIC 9(4).
       PROCEDURE DIVISION USING LK-R.
           INVOKE Doubler "Twice" USING V RETURNING LK-R
           GOBACK.
       END PROGRAM INVLK11.
       END PROGRAM MAINPROG.
