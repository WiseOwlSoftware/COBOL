      *>--- conformance-case
      *> id: suite85_optional_phrases_on_mass_storage
      *> rules: [1985-GR-VII.1.3.5-L2.1, 1985-GR-VII.4.2.4-3]
      *> accept: [85]
      *> requires: [A.3-28, A.3-29, A.3-30, A.3-32, A.3-33]
      *> source-format: fixed
      *>---
      *> §1985:VII.1.3.5: 07 is a successful statement, "However, for
      *> a CLOSE statement with the NO REWIND, REEL/UNIT, or FOR
      *> REMOVAL phrase or for an OPEN statement with the NO REWIND
      *> phrase, the referenced file is on a non-reel/unit medium".
      *> The file is opened in the I-O mode, which only a file on
      *> mass storage can be, so it is on no reel. Each of the
      *> phrases gives 07, and a statement without one 00.
      *> §1985:VII.4.2.4 GR3, table 1, F: CLOSE REEL or UNIT on such a
      *> file is successful, "The file remains in the open mode, the
      *> file position indicator is unchanged": the READ after it
      *> takes the next record, BBBB, then CCCC.
      *> Fails if the status is 00, if the file is closed, or if it
      *> is read from the beginning again.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S85OPM.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "s85opm.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS W-ST.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  F-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01  W-ST PIC XX.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F WITH NO REWIND.
           DISPLAY "OPEN NO REWIND " W-ST.
           MOVE "AAAA" TO F-REC.
           WRITE F-REC.
           MOVE "BBBB" TO F-REC.
           WRITE F-REC.
           MOVE "CCCC" TO F-REC.
           WRITE F-REC.
           CLOSE F WITH NO REWIND.
           DISPLAY "CLOSE NO REWIND " W-ST.
           OPEN I-O F.
           DISPLAY "OPEN " W-ST.
           READ F AT END DISPLAY "NO RECORD".
           DISPLAY "READ " F-REC " " W-ST.
           CLOSE F REEL.
           DISPLAY "CLOSE REEL " W-ST.
           READ F AT END DISPLAY "NO RECORD".
           DISPLAY "READ " F-REC " " W-ST.
           CLOSE F UNIT FOR REMOVAL.
           DISPLAY "CLOSE UNIT FOR REMOVAL " W-ST.
           READ F AT END DISPLAY "NO RECORD".
           DISPLAY "READ " F-REC " " W-ST.
           CLOSE F.
           DISPLAY "CLOSE " W-ST.
           STOP RUN.
