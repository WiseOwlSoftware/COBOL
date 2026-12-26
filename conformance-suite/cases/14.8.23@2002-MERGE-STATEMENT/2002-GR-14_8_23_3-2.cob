      *>--- conformance-case
      *> id: 2002-GR-14_8_23_3-2
      *> rules: [2002-GR-14.8.23.3-2, 2002-GR-14.8.23.3-13,
      *>    2014-GR-14.9.23.3-2, GR-14.9.24.4-2, 2014-GR-14.9.23.3-13,
      *>    2002-SR-14.8.23.2-3, 2014-SR-14.9.23.2-3, SR-14.9.24.3-3,
      *>    GR-14.9.24.4-13, SR-14.9.24.3-12, 2014-SR-14.9.23.2-12,
      *>    2002-SR-14.8.23.2-12, GR-14.9.24.4-7, 2014-GR-14.9.23.3-7,
      *>    2002-GR-14.8.23.3-7]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:14.8.23.3 GR2: a record "containing fewer character
      *> positions than that fixed length is space filled on the
      *> right" when it is released to file-name-1, and GR13 the same
      *> when it is returned to a GIVING file: a) a record described
      *> as a national data item "is filled with national space
      *> characters"; c) "Otherwise, the record is" filled "with
      *> alphanumeric space characters." The USING records hold two
      *> characters, the sort record four and the GIVING record six.
      *> Each filled position is tested against one national space
      *> alone, so a fill with other characters is seen; the
      *> alphanumeric records are shown between brackets.
      *> The USING records are smaller than the fixed-length record of
      *> the merge file; only a larger one is not allowed
      *> (§2002:14.8.23.2 SR3).
      *> The records with national keys are in the order of the
      *> national program collating sequence, an alphabet of literals
      *> that puts D first: with no such alphabet the order of the
      *> MERGE would be the native one, the implementor's.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MRGFILL.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ NAT-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1
           ALPHABET NAT-SEQ FOR NATIONAL IS N"D" N"C" N"B" N"A".
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT NI ASSIGN TO "mrgflni.dat".
           SELECT NI2 ASSIGN TO "mrgflni2.dat".
           SELECT NOUT ASSIGN TO "mrgflno.dat".
           SELECT NS ASSIGN TO "mrgflns.tmp".
           SELECT AI ASSIGN TO "mrgflai.dat".
           SELECT AI2 ASSIGN TO "mrgflai2.dat".
           SELECT AOUT ASSIGN TO "mrgflao.dat".
           SELECT ASO ASSIGN TO "mrgflas.tmp".
       DATA DIVISION.
       FILE SECTION.
       FD NI.
       01 NI-R PIC N(2).
       FD NI2.
       01 NI2-R PIC N(2).
       FD NOUT.
       01 NOUT-R PIC N(6).
       SD NS.
       01 NS-R PIC N(4).
       FD AI.
       01 AI-R PIC X(2).
       FD AI2.
       01 AI2-R PIC X(2).
       FD AOUT.
       01 AOUT-R PIC X(6).
       SD ASO.
       01 ASO-R PIC X(4).
       WORKING-STORAGE SECTION.
       01 EOF PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT NI
           MOVE N"AB" TO NI-R
           WRITE NI-R
           CLOSE NI
           OPEN OUTPUT NI2
           MOVE N"CD" TO NI2-R
           WRITE NI2-R
           CLOSE NI2
           OPEN OUTPUT AI
           MOVE "PQ" TO AI-R
           WRITE AI-R
           CLOSE AI
           OPEN OUTPUT AI2
           MOVE "RS" TO AI2-R
           WRITE AI2-R
           CLOSE AI2
           DISPLAY "NATIONAL"
           MERGE NS ON ASCENDING KEY NS-R
               USING NI NI2
               OUTPUT PROCEDURE IS SHOW-N
           MERGE NS ON ASCENDING KEY NS-R
               USING NI NI2
               GIVING NOUT
           MOVE "N" TO EOF
           OPEN INPUT NOUT
           PERFORM UNTIL EOF = "Y"
               READ NOUT AT END MOVE "Y" TO EOF
                   NOT AT END PERFORM SHOW-NOUT
               END-READ
           END-PERFORM
           CLOSE NOUT
           DISPLAY "ALPHANUMERIC"
           MERGE ASO ON ASCENDING KEY ASO-R
               USING AI AI2
               OUTPUT PROCEDURE IS SHOW-A
           MERGE ASO ON ASCENDING KEY ASO-R
               USING AI AI2
               GIVING AOUT
           MOVE "N" TO EOF
           OPEN INPUT AOUT
           PERFORM UNTIL EOF = "Y"
               READ AOUT AT END MOVE "Y" TO EOF
                   NOT AT END DISPLAY "GIVING [" AOUT-R "]"
               END-READ
           END-PERFORM
           CLOSE AOUT
           STOP RUN.
       SHOW-N.
           MOVE "N" TO EOF
           PERFORM UNTIL EOF = "Y"
               RETURN NS AT END MOVE "Y" TO EOF
                   NOT AT END PERFORM SHOW-NS
               END-RETURN
           END-PERFORM.
       SHOW-NS.
           IF NS-R (1:2) = N"AB"
               DISPLAY "RECORD AB"
           END-IF
           IF NS-R (1:2) = N"CD"
               DISPLAY "RECORD CD"
           END-IF
           IF NS-R (3:1) = N" " AND NS-R (4:1) = N" "
               DISPLAY "FILLED WITH NATIONAL SPACES"
           ELSE
               DISPLAY "FILL IS WRONG"
           END-IF.
       SHOW-NOUT.
           IF NOUT-R (1:2) = N"AB"
               DISPLAY "GIVING AB"
           END-IF
           IF NOUT-R (1:2) = N"CD"
               DISPLAY "GIVING CD"
           END-IF
           IF NOUT-R (3:1) = N" " AND NOUT-R (4:1) = N" "
               AND NOUT-R (5:1) = N" " AND NOUT-R (6:1) = N" "
               DISPLAY "FILLED WITH NATIONAL SPACES"
           ELSE
               DISPLAY "FILL IS WRONG"
           END-IF.
       SHOW-A.
           MOVE "N" TO EOF
           PERFORM UNTIL EOF = "Y"
               RETURN ASO AT END MOVE "Y" TO EOF
                   NOT AT END DISPLAY "RECORD [" ASO-R "]"
               END-RETURN
           END-PERFORM.
